---
title: Use a web API from a script
description: "Talk to an API with curl and jq: status codes, tokens, sending JSON, time limits, trying again, all pages of a list, and a script that does it all."
category: Write better scripts
keywords: [rest api bash, curl api script, call api from bash, bearer token curl, curl http status code, api pagination, link header next, rate limit 429, retry-after, curl retry, curl patch delete, http_code]
related: [commands/curl, guides/jq-step-by-step, howto/send-json-with-curl, howto/keep-passwords-out-of-scripts, howto/try-again-when-it-fails]
exercises: [ask-the-server, did-it-answer, read-the-json, pick-from-the-json]
setup: |
  host_names api.example
  mkdir -p /srv/www/cgi-bin /srv/data .config/shop
  echo 'Authorization: Bearer t-4711-lamp' > .config/shop/header
  chmod 600 .config/shop/header
  cat > /srv/data/orders <<'EOF'
  {"id":1041,"customer":"Ada Olsen","total":229,"status":"sent"}
  {"id":1042,"customer":"Ben & Ida","total":45,"status":"open"}
  {"id":1043,"customer":"Cleo Berg","total":180,"status":"open"}
  {"id":1044,"customer":"Dev Rao","total":24.5,"status":"sent"}
  {"id":1045,"customer":"Ben & Ida","total":90,"status":"open"}
  EOF
  cat > /srv/www/cgi-bin/v1 <<'CGI'
  #!/bin/sh
  # A small API: /status, /stock (429 twice, then an answer), /report (slow),
  # and /orders with a token, in pages of two, with POST, PATCH, PUT, DELETE.
  data=/srv/data/orders
  url=http://api.example/cgi-bin/v1
  answer() { # STATUS JSON [HEADER]
    printf 'Status: %s\nContent-Type: application/json\n' "$1"
    if [ -n "$3" ]; then printf '%s\n' "$3"; fi
    printf '\n%s\n' "$2"
    exit
  }
  problem() { answer "$1" "{\"error\":\"$2\"}" "$3"; }
  field() { printf '%s\n' "$QUERY_STRING" | tr '&' '\n' | sed -n "s/^$1=//p"; }

  case $PATH_INFO in
    /status) answer '200 OK' '{"status":"open","version":3}' ;;
    /report) sleep 4; answer '200 OK' '{"report":"done"}' ;;
    /stock)
      n=$(cat /srv/data/tries 2> /dev/null || echo 0)
      echo $((n + 1)) > /srv/data/tries
      if [ $((n % 3)) != 2 ]; then
        problem '429 Too Many Requests' 'slow down' 'Retry-After: 1'
      fi
      answer '200 OK' '{"lamp":17,"desk":3}' ;;
  esac
  if [ "$HTTP_AUTHORIZATION" != 'Bearer t-4711-lamp' ]; then
    problem '401 Unauthorized' 'missing or wrong token'
  fi
  case $REQUEST_METHOD in
    POST | PUT | PATCH)
      # httpd sets CONTENT_LENGTH only for POST
      body=$(head -c "${CONTENT_LENGTH:-${HTTP_CONTENT_LENGTH:-0}}")
      if [ "$CONTENT_TYPE" != application/json ]; then
        problem '415 Unsupported Media Type' 'send application/json'
      fi
      if ! printf '%s' "$body" | jq -e 'type == "object"' > /dev/null 2>&1; then
        problem '400 Bad Request' 'this is not valid JSON'
      fi ;;
  esac
  id=${PATH_INFO#/orders}
  id=${id#/}
  if [ -n "$id" ]; then
    order=$(jq -c --arg id "$id" 'select(.id == ($id | tonumber? // 0))' "$data")
    if [ -z "$order" ]; then problem '404 Not Found' "there is no order $id"; fi
  fi
  case $REQUEST_METHOD$id in
    GET)
      name=$(busybox-extras httpd -d "$(field customer)")
      page=$(field page)
      list=$(jq -cs --arg name "$name" --argjson page "${page:-1}" --arg url "$url" '
        map(select($name == "" or .customer == $name))
        | (length / 2 | ceil) as $pages
        | {page: $page, pages: $pages, orders: .[2 * $page - 2:2 * $page],
           next: (if $page < $pages then "\($url)/orders?page=\($page + 1)" else null end)}' "$data")
      next=$(printf '%s' "$list" | jq -r '.next // empty')
      answer '200 OK' "$list" "${next:+Link: <$next>; rel=\"next\"}" ;;
    GET*) answer '200 OK' "$order" ;;
    POST)
      if ! printf '%s' "$body" | jq -e .customer > /dev/null; then
        problem '422 Unprocessable Entity' 'customer is missing'
      fi
      id=$(jq -s 'map(.id) | max + 1' "$data")
      new=$(printf '%s' "$body" | jq -c --argjson id "$id" '{id: $id} + . + {status: "open"}')
      printf '%s\n' "$new" >> "$data"
      answer '201 Created' "$new" ;;
    PUT* | PATCH*)
      if [ "$REQUEST_METHOD" = PUT ]; then order="{\"id\":$id}"; fi
      new=$(printf '%s' "$body" | jq -c --argjson old "$order" '$old + .')
      all=$(jq -c --argjson new "$new" 'if .id == $new.id then $new else . end' "$data")
      printf '%s\n' "$all" > "$data"
      answer '200 OK' "$new" ;;
    DELETE?*)
      all=$(jq -c --argjson id "$id" 'select(.id != $id)' "$data")
      printf '%s\n' "$all" > "$data"
      printf 'Status: 204 No Content\n\n' ;;
    *) problem '405 Method Not Allowed' "no $REQUEST_METHOD here" ;;
  esac
  CGI
  chmod 755 /srv/www/cgi-bin/v1
  chown -R nobody /srv/data
  start_web_server /srv/www 80
---

An API is a web address that answers with data instead of a page: the orders of a shop, the weather, the state of a
server. [`curl`](/commands/curl/) asks, [`jq`](/commands/jq/) reads the answer. That's one line, until the server says
no, doesn't answer, or sends only the first page. This guide goes through all of that and ends with
[a script to copy](#a-script-that-does-all-this).

The address here is a small server on this practice machine, which has no internet. A real one begins with `https://`.
Without the `s`, everybody on the way could read your token.

## The first request

The documentation of an API names a base address and the paths behind it. Put the base address in a variable:

```run
api=http://api.example/cgi-bin/v1
curl -sS "$api/status"
curl -sS "$api/status" | jq -r .status
```

```output
{"status":"open","version":3}
open
```

`-s` switches off the progress display, and `-S` brings the error messages back. In a script you always want both. With
a new address, look at the whole answer first, with `| jq .`, before you write a path.

## Did it work?

The orders need a token. This request has none:

```run
curl -sS "$api/orders"; echo "exit status: $?"
```

```output
{"error":"missing or wrong token"}
exit status: 0
```

For `curl`, that's a success: it asked, and there was an answer. What the server thinks about it is in the status code,
a number that comes with every answer. `--fail-with-body` makes `curl` fail from 400 on, and still hands you the text:

```run
curl -sS --fail-with-body "$api/orders"; echo "exit status: $?"
```

```output
{"error":"missing or wrong token"}
curl: (22) The requested URL returned error: 401
exit status: 22
```

(Before version 7.76, there's only `-f`, which throws the text away.)

To decide by the code, get it separately. `-o` writes the text into a file, and `-w` prints the code when everything is
done:

```run
status=$(curl -sS -o answer.json -w '%{http_code}' "$api/orders")
echo "$status"
jq -r .error answer.json
```

```output
401
missing or wrong token
```

| Code | Means | What a script should do |
|---|---|---|
| 200, 201 | done; created | go on |
| 204 | done, and there's nothing to say | go on, but don't expect JSON |
| 301, 302, 308 | the address has moved | use the new one: `curl -sSI` shows it behind `Location:` |
| 400, 415, 422 | something is wrong with what you sent | stop, show the text |
| 401, 403 | the token is missing or wrong; not allowed | stop |
| 404 | there's no such thing | stop, or go on if that can happen |
| 429 | too many requests | wait, then try again |
| 500, 502, 503, 504 | the server has a problem | try again a few times |
| 000 | no answer at all | see what `curl` says |

## The token

Most APIs want a header like `Authorization: Bearer t-4711-lamp`. `curl -H "Authorization: Bearer $token"` works, but as
long as `curl` runs, everybody on the machine can read it with `ps`. Put the whole line into a file that only you can
read, and write `-H @` and its name:

```sh
mkdir -p ~/.config/shop
install -m 600 /dev/null ~/.config/shop/header   # empty; replaces an old one
nano ~/.config/shop/header                       # Authorization: Bearer …
```

```run
key=~/.config/shop/header
curl -sS -H @"$key" "$api/orders/1042"
```

```output
{"id":1042,"customer":"Ben & Ida","total":45,"status":"open"}
```

If the token is in a variable, as on most CI systems, hand the line over through the input:

```sh
curl -sS -H @- "$api/orders" <<< "Authorization: Bearer $SHOP_TOKEN"
```

`--config FILE`, or `--config -` for the input, does the same for any option. The file then has lines such as
`header = "Authorization: Bearer …"`. [How do I keep passwords out of my script?](/howto/keep-passwords-out-of-scripts/)
has more about such files.

## Ask for something in particular

Values go after a `?` in the address. `-G` puts them there, and `--data-urlencode` takes care of spaces, `&` and
accents:

```run
curl -sS -H @"$key" -G --data-urlencode 'customer=Ben & Ida' \
  "$api/orders" | jq -c '.orders[]'
```

```output
{"id":1042,"customer":"Ben & Ida","total":45,"status":"open"}
{"id":1045,"customer":"Ben & Ida","total":90,"status":"open"}
```

Use the option again for every further value. Pasted into the address by hand, the `&` would end the name after `Ben`.

## Send JSON

Build it with `jq -n`, so that quotes in a value can't break it. `-d` sends it as a POST request, which usually means
"create this":

```run
order=$(jq -n --arg customer 'Eva "Evi" Lund' --argjson total 60 \
  '{customer: $customer, total: $total}')
answer=$(curl -sS --fail-with-body -H @"$key" \
  -H 'Content-Type: application/json' -d "$order" "$api/orders")
echo "$answer"
id=$(jq -r .id <<< "$answer")
```

```output
{"id":1046,"customer":"Eva \"Evi\" Lund","total":60,"status":"open"}
```

The answer has the number of the new order in it. Keep it, you'll need it for everything that comes later.

From `curl` 7.82 on, `--json "$order"` stands for `-d` and the header together. [How do I send JSON with
curl?](/howto/send-json-with-curl/) shows files and lists.

## Change and delete

`-X` names another method. What the methods do is up to the API, but nearly all follow this custom:

| Method | Usually |
|---|---|
| GET | reads, and changes nothing |
| POST | creates something new, each time |
| PUT | replaces the whole thing with what you send |
| PATCH | changes only the fields that you send |
| DELETE | deletes |

```run
curl -sS -H @"$key" -X PATCH -H 'Content-Type: application/json' \
  -d '{"status":"sent"}' "$api/orders/$id"
```

```output
{"id":1046,"customer":"Eva \"Evi\" Lund","total":60,"status":"sent"}
```

With PUT, the customer and the total would be gone now.

Before you delete, look at what the address stands for. There's no question and no way back:

```run
curl -sS -H @"$key" "$api/orders/$id" | jq -r .customer
curl -sS -H @"$key" -X DELETE -w '%{http_code}\n' "$api/orders/$id"
curl -sS -H @"$key" -X DELETE -w '%{http_code}\n' "$api/orders/$id"
```

```output
Eva "Evi" Lund
204
{"error":"there is no order 1046"}
404
```

If `$id` were empty, the request would go to `/orders/`. Some servers take that for the whole list. In a script,
`${id:?}` stops before that.

## Set a time limit

Without a limit, `curl` waits for a silent server as long as it takes, and your script with it:

```run
curl -sS --max-time 1 "$api/report"
echo "exit status: $?"
```

```output
curl: (28) Operation timed out after … milliseconds with 0 bytes received
exit status: 28
```

`--connect-timeout` is for finding the server and connecting, `--max-time` for the whole request. In real life, take 5
and 30 seconds, and more for large answers.

## Try again, but only when it makes sense

A busy server is often fine again a second later. This one refuses twice, with a 429, and then answers:

```run
curl -fsS --retry 3 "$api/stock"
```

```output
curl: (22) The requested URL returned error: 429
curl: (22) The requested URL returned error: 429
{"lamp":17,"desk":3}
```

`--retry 3` allows three more tries. It waits 1 second, then 2, then 4. If the server names the pause in a header called
`Retry-After`, `curl` keeps to it, even if that's an hour. `--max-time` counts for each try. `--retry-max-time 60` ends the
trying after a minute, or at once if the server asks for a longer pause. Check the status code yourself then, as the script
below does: `curl` 8.14 ends with exit status 0 in the second case, even with `-f`.

`curl` tries again after a timeout, after 408 and 429, and after 500, 502, 503 and 504. It doesn't after 400, 401 or
404, and that's right: the same request would get the same answer, and some servers lock out those who keep asking with
a wrong token. If nothing listens on the port at all, it needs `--retry-connrefused` as well.

**Don't use `--retry` with a POST request.** After a timeout, you can't know whether the order got through and only the
answer was lost. The second try would order again. GET, PUT and DELETE can be repeated, because the result is the same
after two times. Some APIs offer a way out for POST: you send an `Idempotency-Key` header with a value of your own, and
the server recognises the repetition.

Without `-f` or `-o`, the answers of all tries come out one after another:

```run
curl -sS --retry 3 "$api/stock" | jq -c .
```

```output
{"error":"slow down"}
{"error":"slow down"}
{"lamp":17,"desk":3}
```

The same happens with `--fail-with-body`. With `-o FILE`, only the last one is left in the file. That's how the script below
does it.

## All pages of a list

Long lists come in pieces. If you don't look, you work with the first piece and never notice. Here there are two orders
on each page:

```run
curl -sS -H @"$key" "$api/orders" | jq -c 'del(.orders)'
```

```output
{"page":1,"pages":3,"next":"http://api.example/cgi-bin/v1/orders?page=2"}
```

If the answer says how many pages there are, count:

```run
page=1 pages=1
while (( page <= pages )); do
  answer=$(curl -sS --fail-with-body -H @"$key" "$api/orders?page=$page") ||
    break
  jq -r '.orders[] | "\(.id) \(.customer)"' <<< "$answer"
  pages=$(jq .pages <<< "$answer")
  page=$(( page + 1 ))
done
```

```output
1041 Ada Olsen
1042 Ben & Ida
1043 Cleo Berg
1044 Dev Rao
1045 Ben & Ida
```

If there's only a page number and no total, stop at the first page with an empty list. Many APIs let you ask for larger
pages, often with `per_page` or `limit`. That saves requests.

Better than counting is the address of the next page, if the server sends one: follow it until there's none. The script
below does that with `next`. Others, such as GitHub, send it in a header:

```run
link=$(curl -sS -H @"$key" -o page.json -w '%header{link}' "$api/orders")
echo "$link"
sed -n 's/.*<\([^>]*\)>; rel="next".*/\1/p' <<< "$link"
```

```output
<http://api.example/cgi-bin/v1/orders?page=2>; rel="next"
http://api.example/cgi-bin/v1/orders?page=2
```

`%header{link}` needs `curl` 7.84 or newer. Before that, write the headers into a file with `-D headers.txt`.

## A script that does all this

One function talks to the server. Everything else calls it and needn't think about codes and limits:

```run
cat > open-orders <<'END'
#!/usr/bin/env bash
# Lists the open orders of the shop and what they are worth.
set -euo pipefail

url=${SHOP_API:-http://api.example/cgi-bin/v1}
key=${SHOP_KEY:-$HOME/.config/shop/header}
if [[ ! -r $key ]]; then echo "can't read the token in $key" >&2; exit 1; fi
body=$(mktemp)
trap 'rm -f "$body"' EXIT

# api METHOD PATH [CURL OPTION]...
# Prints the answer. Says what went wrong and fails if there is none.
api() {
  local method=$1 path=$2 status reason
  shift 2
  local options=(-sS --connect-timeout 5 --max-time 30 -H @"$key")
  # The others could do something twice.
  case $method in
    GET | PUT | DELETE) options+=(--retry 3 --retry-max-time 60) ;;
  esac

  if ! status=$(curl "${options[@]}" -X "$method" "$@" \
      -o "$body" -w '%{http_code}' "$url/$path"); then
    echo "$method $path: no answer from $url" >&2
    return 1
  fi
  if [[ $status == 2?? ]]; then
    cat "$body"
    return
  fi
  reason=$(jq -er .error "$body" 2> /dev/null) ||
    reason=$(head -c 300 "$body")
  echo "$method $path: status $status, $reason" >&2
  return 1
}

# all_orders: prints the orders of all pages, one on each line
all_orders() {
  local next=orders page
  while [[ -n $next ]]; do
    page=$(api GET "$next") || return 1
    jq -c '.orders[]' <<< "$page" || return 1
    next=$(jq -r '.next // empty' <<< "$page") || return 1
    next=${next#"$url/"}
  done
}

orders=$(all_orders)
jq -rs 'map(select(.status == "open"))
  | (.[] | "\(.id)  \(.customer): \(.total)"),
    "\(length) open, \(map(.total) | add // 0) euros"' <<< "$orders"
END
bash open-orders
```

```output
1042  Ben & Ida: 45
1043  Cleo Berg: 180
1045  Ben & Ida: 90
3 open, 315 euros
```

The same with a server that isn't there, with an old token, and with a wrong address:

```run
SHOP_API=http://api.example:81 bash open-orders
echo 'Authorization: Bearer old' > old-key
SHOP_KEY=old-key bash open-orders
SHOP_API=http://api.example/v1 bash open-orders; echo "exit status: $?"
```

```output
curl: (7) Failed to connect to api.example port 81 after … ms: Could not connect to server
GET orders: no answer from http://api.example:81
GET orders: status 401, missing or wrong token
GET orders: status 404, <HTML><HEAD><TITLE>404 Not Found</TITLE></HEAD>
<BODY><H1>404 Not Found</H1>
The requested URL was not found
</BODY></HTML>
exit status: 1
```

- `-o "$body"` and `-w` keep the text and the code apart. The text of a refusal goes into the message, and never to the
  output, where `jq` would take it for data.
- `api POST orders --json "$order"` creates an order: all further arguments are options for `curl`.
- `orders=$(all_orders)` fetches everything before the first line is printed. If page 3 fails, the script stops and
  doesn't show half a list as if it were the whole one.
- `${next#"$url/"}` cuts the base address off, so that `api` gets a path. Should `next` ever name another server, the
  request still goes to yours, which doesn't know such an address. Nobody else gets the token.
- `|| return 1` is necessary behind every step. Inside `$( )`, [`set -e` doesn't work](/guides/strict-mode/) by itself, and
  an answer without orders in it would end as `0 open, 0 euros`.
- The two variables with `:-` let you try the script with a test server.

## Work with a saved answer

While you're writing the `jq` part, don't ask the server each time. Save one answer, and try your filters on it. It's
faster, the data stays the same, and it doesn't count for a limit:

```run
curl -sS --fail-with-body -H @"$key" -o sample.json "$api/orders?page=2"
jq -r '.orders[] | select(.status == "open") | .customer' sample.json
```

```output
Cleo Berg
```

Such a file is also good for tests. [Test your scripts](/guides/test-your-scripts/) shows how to put a fake in the place
of a command, here a `curl` that hands out the file. Change `sample.json` by hand to see what happens with an empty list
or a missing field. Before it goes into Git, replace the names of real customers.

## Usual mistakes

This one looks like a problem of `jq`:

```run
curl -sS http://api.example/v1/status | jq .
```

```output
jq: parse error: Invalid numeric literal at line 1, column …
```

It got a web page: here because of a wrong address, elsewhere because of a login page or a server in between. Look at
the first lines without `jq`, and check the status before you read the answer. Some servers send JSON only if you ask
for it with `-H 'Accept: application/json'`.

- **`-d` without `Content-Type: application/json`.** `curl` then says that it's a web form. Many servers answer with 415
  or 400.
- **An `&` in an address without quotes.** For the shell, the command ends there and runs in the
  [background](/syntax/background/), without the rest of the address.
- **JSON pasted together** as in `"{\"customer\":\"$name\"}"`. It works until a name has a quote in it. Between single
  quotes, `$name` isn't filled in at all.
- **`curl … | jq …` without `set -o pipefail`.** The failure of `curl` is lost, and an empty input is no error for `jq`.
- **The word `null` as a value.** A field that's missing gives `null`, and the script goes on with that. `jq -er` fails
  instead. See [Cannot iterate over null](/errors/cannot-iterate-over-null/).
- **The token in the log.** `set -x` prints every variable that is filled in, and `curl -v` every header that is sent.
  With `-H @"$key"`, `set -x` shows only the name of the file. If a token has been in a log or in Git, ask for a new
  one.
- **`-k` because of a certificate.** Then your token goes to whoever answers. [SSL certificate
  problem](/errors/ssl-certificate-problem/) shows what to do instead.
