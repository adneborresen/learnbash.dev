---
title: base64
description: Turns any data into plain letters and digits and back, which is an encoding, not encryption.
category: Archives and copies
keywords: [encode, decode base64, base64 decode, kubernetes secret, convert to text, encode image, jwt, decode jwt token]
usage: base64 [OPTION]... [FILE]
options:
  - flags: ["-d", "--decode"]
    text: Turn base64 text back into the original data.
  - flags: ["-w", "--wrap"]
    arg: COLUMNS
    text: Start a new line after this many characters; 0 puts everything on one line.
  - flags: ["-i", "--ignore-garbage"]
    text: When decoding, skip characters that don't belong to base64.
related: [commands/sha256sum, commands/xxd, commands/curl, commands/jq]
exercises: []
setup: |
  printf 'desk lamp, brass, 40 cm high, with a two metre cable and a switch\n' > item.txt
  echo eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9.eyJzdWIiOiJhZGEiLCJyb2xlIjoiZWRpdG9yIiwiZXhwIjoxNzkwMDAwMDAwfQ.c2lnbmF0dXJl > token.txt
---

## Decode

```run
echo 'T3JkZXIgMTAwMSBpcyByZWFkeQ==' | base64 -d; echo
```

```output
Order 1001 is ready
```

Base64 text contains only letters, digits, `+`, `/` and sometimes one or two `=` at the end. You meet
it in e-mails, web tokens, certificates and Kubernetes secrets. The extra `echo` only adds a new
line, because the decoded text has none.

## Encode

```run
printf '%s' 'Order 1001 is ready' | base64
```

```output
T3JkZXIgMTAwMSBpcyByZWFkeQ==
```

Use `printf '%s'` for this and not `echo`. `echo` adds a newline, and it becomes part of the result:

```run
echo 'Order 1001 is ready' | base64
```

```output
T3JkZXIgMTAwMSBpcyByZWFkeQo=
```

That one character too many is a common reason why an encoded password or key is refused.

## Files, and long results

Give a file name to encode a file, and use `>` to save the result. Lines are wrapped after 76
characters:

```run
base64 item.txt
```

```output
ZGVzayBsYW1wLCBicmFzcywgNDAgY20gaGlnaCwgd2l0aCBhIHR3byBtZXRyZSBjYWJsZSBhbmQg
YSBzd2l0Y2gK
```

`-w 0` puts everything on one line, as settings files and web requests usually want it:

```run
encoded=$(base64 -w 0 item.txt)
echo "${#encoded} characters"
```

```output
88 characters
```

The result is about a third larger than the original: three bytes become four characters.

## Read a web token (JWT)

A token that begins with `eyJ` consists of three parts with dots between them. The middle one is JSON in base64 and says who it's for.
It uses `-` and `_` instead of `+` and `/`, so change them back first:

```run
jq -R 'split(".")[1] | gsub("-"; "+") | gsub("_"; "/") | @base64d | fromjson' token.txt
```

```output
{
  "sub": "ada",
  "role": "editor",
  "exp": 1790000000
}
```

`exp` is the time when it expires: `date -d @1790000000` [turns it into a date](/howto/timestamp-to-date/). Don't paste a real token into a
website that decodes it. Until it expires, it opens your account for whoever has it.

## It hides nothing

Anybody can decode base64; there's no key. A password in base64 is a readable password. Treat it like
one: don't post it, and don't put it in a repository.

## Usual mistakes

- **"invalid input"**: something doesn't belong there, often a `$`, a quote or a piece missing from
  copying. [Web tokens](#read-a-web-token-jwt) leave out the `=` at the end. Older versions complain about that, after printing the
  right text.
- **Unreadable output on the terminal.** The data wasn't text. Save it with
  `base64 -d data.txt > data.bin`. The command `file data.bin` tells what it is.
- **`-w` is unknown on macOS.** Its version never wraps, so leave the option out there.
