---
title: How do I send JSON with curl?
description: Send JSON to an API with curl, build it safely from variables with jq, read the answer, and see the error message of the server.
category: Network
keywords: [post json, curl json data, api request bash, application/json, variables in json, curl -d, jq --arg, rest api, webhook, escape quotes json]
related: [commands/curl, guides/use-a-web-api, commands/jq, guides/read-csv-and-json, howto/keep-passwords-out-of-scripts, howto/send-a-message-when-it-fails]
exercises: [ask-the-server, read-the-json]
setup: |
  host_names api.example
  mkdir -p /srv/www/cgi-bin
  cat > /srv/www/cgi-bin/orders <<'CGI'
  #!/bin/sh
  data=$(head -c "${CONTENT_LENGTH:-0}")
  answer() { printf 'Status: %s\nContent-Type: application/json\n\n%s\n' "$1" "$2"; }
  if [ "$CONTENT_TYPE" != application/json ]; then
    answer '415 Unsupported Media Type' '{"error":"this is not application/json"}'
  elif ! product=$(printf '%s' "$data" | jq -ce .product 2> /dev/null); then
    answer '400 Bad Request' '{"error":"no product, or not valid JSON"}'
  else
    answer '201 Created' "{\"id\":1043,\"product\":$product}"
  fi
  CGI
  chmod 755 /srv/www/cgi-bin/orders
  start_web_server /srv/www 80
  printf '{\n  "product": "bookend",\n  "count": 5\n}\n' > order.json
---

```run
product='desk lamp 24"'
count=2
json=$(jq -n --arg product "$product" --argjson count "$count" \
  '{product: $product, count: $count}')
curl -fsS -H 'Content-Type: application/json' -d "$json" \
  http://api.example/cgi-bin/orders
```

```output
{"id":1043,"product":"desk lamp 24\""}
```

`jq -n` builds the JSON. `--arg` puts in a text, with everything that JSON needs around quotes and line breaks.
`--argjson` puts in a number, or `true` and `false`. `-d` sends the result, and makes the request a POST. The
header tells the server that it's JSON.

A Bash array becomes a list with `jq -n '{products: $ARGS.positional}' --args "${items[@]}"`.

(`api.example` is a small web server on this practice machine.)

## A fixed text, or a file

Without variables, single quotes are enough. `@` sends the contents of a file:

```run
curl -fsS -H 'Content-Type: application/json' -d '{"product":"bookend"}' \
  http://api.example/cgi-bin/orders
curl -fsS -H 'Content-Type: application/json' -d @order.json \
  http://api.example/cgi-bin/orders
```

```output
{"id":1043,"product":"bookend"}
{"id":1043,"product":"bookend"}
```

From version 7.82 on, `curl --json '{"product":"bookend"}' URL` does the same as `-d` and the header together, and
also asks for JSON as the answer.
Ubuntu 22.04 and other older systems don't have it yet.

## Use the answer

```run
id=$(curl -fsS -H 'Content-Type: application/json' -d @order.json \
  http://api.example/cgi-bin/orders | jq -r .id)
echo "order number $id"
```

```output
order number 1043
```

In a script, put `set -o pipefail` at the top. Otherwise a failure of `curl` is lost, because `jq` is the last
command. If the answer has no `id`, `jq -r` prints the word `null`. `jq -er` fails then.

## Why doesn't the server accept it?

`-f` ends with an error, but hides what the server says about it. `--fail-with-body` shows both:

```run
curl -sS --fail-with-body -H 'Content-Type: application/json' \
  -d '{"produkt":"bookend"}' http://api.example/cgi-bin/orders
```

```output
{"error":"no product, or not valid JSON"}
curl: (22) The requested URL returned error: 400
```

(In versions before 7.76, leave out the option: then you see the message, but `curl` counts it as success.)

## With a key

Most APIs want a key in a second header. Don't write it on the command line, where others can see it with `ps`;
`-H @-` reads the header from the input:

```sh
curl -fsS -H @- -H 'Content-Type: application/json' -d "$json" \
  https://api.example.com/orders <<< "Authorization: Bearer $token"
```

[How do I keep passwords out of my script?](/howto/keep-passwords-out-of-scripts/) says where `$token` should
come from.

## Usual mistakes

- **`-d '{"product":"$product"}'`** sends the characters `$product`. Bash fills in nothing between single
  quotes.
- **`-d "{\"product\":\"$product\"}"`** works until a value contains a quote, a backslash or a line break. Then
  the JSON is broken. Use `jq`.
- **No header.** `curl -d` then says that it's a web form, and many servers answer with 415 or 400.
- **`-X POST`** isn't needed with `-d`. For other methods, name them: `-X PUT` or `-X PATCH`, and `-d` as
  before.
- **`jq: invalid JSON text passed to --argjson`**: the value isn't a number. Texts need `--arg`.
