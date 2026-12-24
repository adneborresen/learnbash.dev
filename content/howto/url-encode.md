---
title: How do I encode a text for a URL?
description: Turn spaces, ampersands and accents into %20, %26 and so on in Bash, with jq, with curl or without either.
category: Text and variables
keywords: [urlencode, percent encoding, "%20", escape url, query string, encode special characters, urldecode, decode url, data-urlencode, spaces in url]
related: [commands/curl, commands/jq, commands/printf, howto/send-json-with-curl, syntax/quoting]
setup: |
  host_names shop.example
  mkdir -p /srv/www/cgi-bin
  cat > /srv/www/cgi-bin/search <<'CGI'
  #!/bin/sh
  printf 'Content-Type: text/plain\n\nThe server got: %s\n' "$QUERY_STRING"
  CGI
  chmod 755 /srv/www/cgi-bin/*
  start_web_server /srv/www 80
---

```run
text="desk lamp & café"
encoded=$(jq -rn --arg t "$text" '$t | @uri')
echo "https://shop.example/search?q=$encoded"
```

```output
https://shop.example/search?q=desk%20lamp%20%26%20caf%C3%A9
```

`--arg t` gives [`jq`](/commands/jq/) the text as a variable, and `@uri` encodes it. `-n` means that there's no input to
read, `-r` prints the result without quotes.

Encoding is needed because a space ends an address, `&` begins the next field, and `#` cuts off the rest.

## With `curl`, leave it to `curl`

`--data-urlencode` encodes a value, and `-G` puts it after a `?` at the end of the address:

```run
curl -sG --data-urlencode "q=$text" http://shop.example/cgi-bin/search
```

```output
The server got: q=desk+lamp+%26+caf%c3%a9
```

After the `?`, `+` means a space too, and small letters in the codes make no difference. Repeat the option for more
fields.
`shop.example` is a small server on this practice machine.

## Without `jq`

```run
urlencode() {
  local LC_ALL=C text=$1 i c
  for (( i = 0; i < ${#text}; i++ )); do
    c=${text:i:1}
    if [[ $c == [a-zA-Z0-9._~-] ]]; then
      printf '%s' "$c"
    else
      printf -v c '%d' "'$c"
      printf '%%%02X' "$(( c & 255 ))"
    fi
  done
  echo
}
urlencode "$text"
```

```output
desk%20lamp%20%26%20caf%C3%A9
```

Letters, digits and `. _ ~ -` stay. Everything else becomes `%` and the number of the byte in hexadecimal. `LC_ALL=C`
makes Bash count bytes instead of characters, because `é` has two. A quote in front of a character is how `printf` is
asked for its number.

## Decode

Every `%` becomes `\x`, and `%b` turns `\x20` and so on back into characters:

```run
encoded="desk%20lamp+%26+caf%C3%A9"
spaces=${encoded//+/ }
printf '%b\n' "${spaces//%/\\x}"
```

```output
desk lamp & café
```

Leave out the line with `+` if the text is part of a path. There, a plus sign is only a plus sign.

## Usual mistakes

- **Encoding the whole address.** Then `https://` becomes `https%3A%2F%2F`. Encode only the value of a field, or one part
  of a path.
- **Encoding twice** turns `%20` into `%2520`, and the server sees `%20` in the text.
- **Only replacing the spaces**, with `${text// /%20}`, works until the first `&` or `#`.
- **An address without quotes.** `curl http://…?q=lamp&page=2` ends at the `&` for the shell, and `curl` runs in the
  [background](/syntax/background/). Put it in quotes.
