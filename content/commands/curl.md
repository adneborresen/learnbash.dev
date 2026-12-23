---
title: curl
description: Requests a web address, to download a file, test a website or talk to an API.
category: Network
keywords: [http request, download file, call api, test website, post json, status code, rest api, check url, save file, curl save output, follow redirect, curl basic auth, "curl: (23) Failure writing output to destination"]
usage: curl [OPTION]... URL...
options:
  - flags: ["-o", "--output"]
    arg: FILE
    text: Save the answer in this file.
  - flags: ["-O", "--remote-name"]
    text: Save the answer in a file with the name from the end of the address.
  - flags: ["-L", "--location"]
    text: Follow redirects to the new address.
  - flags: ["-s", "--silent"]
    text: Show no progress and no error messages.
  - flags: ["-S", "--show-error"]
    text: Show error messages even together with -s.
  - flags: ["-f", "--fail"]
    text: Fail on answers such as 404 or 500 instead of printing the error page.
  - flags: ["-i", "--show-headers", "--include"]
    text: Show the headers of the answer in front of the content.
  - flags: ["-I", "--head"]
    text: Ask only for the headers, not for the content.
  - flags: ["-v", "--verbose"]
    text: Show the whole conversation, with the connection and what was sent.
  - flags: ["-H", "--header"]
    arg: LINE
    text: "Send this header, such as 'Accept: application/json'."
  - flags: ["-d", "--data"]
    arg: DATA
    text: Send this data with a POST request; @file sends the contents of a file.
  - flags: ["--data-raw"]
    arg: DATA
    text: Send this data with a POST request exactly as it is, even if it begins with @.
  - flags: ["--json"]
    arg: DATA
    text: Send this JSON with a POST request and set the headers for it.
  - flags: ["-X", "--request"]
    arg: METHOD
    text: Use this method, such as PUT or DELETE.
  - flags: ["-u", "--user"]
    arg: NAME:PASSWORD
    text: Log in with this name and password; without the password, curl asks for it.
  - flags: ["-w", "--write-out"]
    arg: FORMAT
    text: Print information about the request at the end, such as '%{http_code}'.
  - flags: ["-m", "--max-time"]
    arg: SECONDS
    text: Give up when the whole request takes longer than this.
  - flags: ["--connect-timeout"]
    arg: SECONDS
    text: Give up when the connection is not made within this time; the download itself may take longer.
  - flags: ["--retry"]
    arg: NUMBER
    text: Try again up to this many times after a temporary problem.
  - flags: ["-C", "--continue-at"]
    arg: POSITION
    text: Continue a download that was interrupted; with - curl finds out itself where.
  - flags: ["-F", "--form"]
    arg: NAME=VALUE
    text: Send a form field, or upload a file with name=@file.
  - flags: ["-b", "--cookie"]
    arg: DATA
    text: Send these cookies, written as name=value, or read them from a file.
  - flags: ["-A", "--user-agent"]
    arg: NAME
    text: Tell the server that you are this program or browser.
  - flags: ["--compressed"]
    text: Ask for a compressed answer and uncompress it.
  - flags: ["-k", "--insecure"]
    text: Accept an invalid certificate. Anybody in between can then read and change the data.
related: [commands/wget, guides/use-a-web-api, commands/jq, commands/ss, guides/website-is-down, errors/could-not-resolve-host, howto/use-a-proxy]
exercises: [ask-the-server, did-it-answer, read-the-json]
setup: |
  host_names shop.example
  mkdir -p /srv/www/cgi-bin
  printf '<h1>Shop</h1>\n<p>Open until 18:00</p>\n' > /srv/www/index.html
  printf '{"product":"lamp","price":29}\n' > /srv/www/lamp.json
  printf 'desk lamp,29\noffice chair,89\n' > /srv/www/prices.csv
  cat > /srv/www/cgi-bin/busy <<'CGI'
  #!/bin/sh
  printf 'Status: 503 Service Unavailable\nContent-Type: text/plain\n\nBack soon\n'
  CGI
  cat > /srv/www/cgi-bin/old <<'CGI'
  #!/bin/sh
  printf 'Status: 302 Found\nLocation: /lamp.json\n\n'
  CGI
  cat > /srv/www/cgi-bin/orders <<'CGI'
  #!/bin/sh
  printf 'Content-Type: text/plain\n\n%s: %s\n' "$REQUEST_METHOD" "$(head -c "${CONTENT_LENGTH:-0}")"
  CGI
  chmod 755 /srv/www/cgi-bin/*
  start_web_server /srv/www 80
---

## See what an address answers

```run
curl http://shop.example/lamp.json
```

```output
{"product":"lamp","price":29}
```

`curl` prints the answer. `shop.example` is a small web server on this practice machine, which has no
internet. Quote addresses that contain `&`, `?` or `*`, because these mean something to the shell.

## Download a file

```run
curl -fsSL -o prices.csv http://shop.example/prices.csv
cat prices.csv
```

```output
desk lamp,29
office chair,89
```

`-o` names the file; `-O` takes the name from the address. The four letters in front are a good habit:
**f**ail on an error page instead of saving it, no progress display (**s**), but **S**how errors, and
follow redirects (**L**).

Without `-f`, `curl` is content with any answer, and your file contains something like this:

```run
curl -s http://shop.example/price.csv
```

```output
<HTML><HEAD><TITLE>404 Not Found</TITLE></HEAD>
<BODY><H1>404 Not Found</H1>
The requested URL was not found
</BODY></HTML>
```

## Is the website all right?

The status code tells. Throw the content away and print only the code:

```run
curl -s -o /dev/null -w '%{http_code}\n' http://shop.example/
curl -s -o /dev/null -w '%{http_code}\n' http://shop.example/cgi-bin/busy
```

```output
200
503
```

| Code | Means |
|---|---|
| 200 | all right |
| 301, 302 | the page is elsewhere; `-L` goes there |
| 401, 403 | log in first, or not allowed |
| 404 | no such page |
| 500, 502, 503 | the server or the program behind it has a problem |
| 000 | no answer at all |

`-I` shows only the headers, `-i` headers and content:

```run
curl -i http://shop.example/cgi-bin/old
```

```output
HTTP/1.1 302 Found
Location: /lamp.json
```

## Send data to an API

```run
curl --json '{"product":"lamp"}' http://shop.example/cgi-bin/orders
curl -d 'product=lamp' -d 'count=2' http://shop.example/cgi-bin/orders
curl -X DELETE http://shop.example/cgi-bin/orders
```

```output
POST: {"product":"lamp"}
POST: product=lamp&count=2
DELETE: 
```

`-d` already makes it a POST, so `-X POST` isn't needed. Versions before 7.82 have no `--json`; there,
use `-H 'Content-Type: application/json' -d '…'`. Most APIs want a key in a header:

```sh
curl -sS -H "Authorization: Bearer $TOKEN" https://api.example.com/orders | jq .
```

## In scripts

With `-f`, an error page counts as a failure. Always set a time limit, or a silent server can hold up
the script for minutes. `-m 10` allows ten seconds for everything; for a large download, use
`--connect-timeout 10`, which only limits the connecting:

```run
if curl -fsS -m 10 -o page.html http://shop.example/cgi-bin/busy; then
  echo "all right"
else
  echo "the shop doesn't answer properly"
fi
```

```output
curl: (22) The requested URL returned error: 503
the shop doesn't answer properly
```

## Usual mistakes

- **"Could not resolve host"**: the name is misspelt, or DNS doesn't work.
- **"Could not connect to server"** (exit status 7), in older versions "Connection refused": usually the
  machine answers, but nothing listens on that port.
- **`curl: (23) Failure writing output to destination`**: `curl` got the answer and couldn't get rid of it. The disk is full, the folder after
  `-o` doesn't exist or isn't yours, or the program after a pipe has ended, as `head -n 1` does after its line. The last one is harmless.
- **Nothing is printed.** The answer may be a redirect. Add `-L`, or look with `-i`.
- **"Binary output can mess up your terminal"**: the answer isn't text. Save it with `-o`.
- **The address is cut off at `&`.** Put it in quotes.
- **`-k` because of a certificate error.** Then nothing proves whom you're talking to. Look with `-v` at
  what's wrong with the certificate.
- **Passwords in the command** stay in your history and can be seen in the process list. Use `-u name`
  and type the password, or a `~/.netrc` file.
