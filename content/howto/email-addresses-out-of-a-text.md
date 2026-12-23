---
title: How do I get the email addresses out of a text?
description: Extract email addresses, web addresses and IP addresses from files with grep -oE, each one once, and what such patterns miss.
category: Text and variables
keywords: [extract emails from file, find email addresses, email regex, extract urls from text, find links, extract ip addresses, ip regex, "grep -o email"]
related: [commands/grep, guides/wildcards-and-regular-expressions, howto/numbers-out-of-a-text, howto/text-out-of-html, syntax/regex-match]
exercises: [emails-in-a-mess, just-the-match]
setup: |
  cat > inbox.txt <<'XSETUPX'
  Please write to ada@shop.example, not to Ada@old-shop.example.
  Ben Berg <ben.berg+lamps@mail.example> sent logo@2x.png again.
  Photos: https://shop.example/lamps?page=2 (old: http://old.example/).
  Order 1042 is from ADA@shop.example, version 1.4.2 of the form.
  XSETUPX
  cat > login.log <<'XSETUPX'
  08:14 login failed from 10.0.0.7
  08:15 login failed from 192.168.1.20:50312
  08:15 login failed from 10.0.0.7
  XSETUPX
---

```run
grep -oE '[A-Za-z0-9._%+-]+@[A-Za-z0-9.-]+\.[A-Za-z]{2,}' inbox.txt
```

```output
ada@shop.example
Ada@old-shop.example
ben.berg+lamps@mail.example
logo@2x.png
ADA@shop.example
```

`-o` prints only what matches, each match on its own line. The pattern (with `-E`) reads: characters that are usual in a
name, an `@`, more characters, a dot, and at least two letters. Because the end must be letters, the full stop after
`old-shop.example` isn't taken.

## Each address once

Capital letters make no difference in practice, so make them small before you sort:

```run
pattern='[A-Za-z0-9._%+-]+@[A-Za-z0-9.-]+\.[A-Za-z]{2,}'
grep -oE "$pattern" inbox.txt | tr 'A-Z' 'a-z' | sort -u
```

```output
ada@old-shop.example
ada@shop.example
ben.berg+lamps@mail.example
logo@2x.png
```

For all files of a folder, write `grep -rhoE "$pattern" notes`. `-r` also searches the folders inside, `-h` leaves out
the file names.

## Good enough, not perfect

- `logo@2x.png` is the name of a picture. Leave such names out with `| grep -vE '\.(png|jpg)$'`.
- `müller@shop.example` and `o'neil@shop.example` are allowed, but the pattern finds only a part of them or nothing.
- `ada@shop.exmaple` looks right to any pattern. Whether an address exists, only a message to it can tell.

So look through the list before you use it.

## Web addresses

Take everything up to a space, a quote or a bracket. The last character may not be a full stop or a comma either:

```run
grep -oE "https?://[^][:space:]\"'<>()]*[^][:space:]\"'<>().,;:!?]" inbox.txt
```

```output
https://shop.example/lamps?page=2
http://old.example/
```

Addresses without `https://`, such as `www.shop.example`, aren't found. For the links of a web page, see
[text out of HTML](/howto/text-out-of-html/).

## IP addresses

Three times one to three digits and a dot, then one to three digits. Here with the number of times each occurs:

```run
grep -owE '([0-9]{1,3}\.){3}[0-9]{1,3}' login.log | sort | uniq -c
```

```output
      2 10.0.0.7
      1 192.168.1.20
```

`-w` wants whole words, so nothing is cut out of a longer number. The pattern also accepts `999.1.1.1` and a version such
as `1.2.3.4`. Addresses of the newer kind, such as `fe80::1`, need another pattern.

## In a variable

```run
line='Ben Berg <ben.berg+lamps@mail.example>'
[[ $line =~ $pattern ]] && echo "${BASH_REMATCH[0]}"
```

```output
ben.berg+lamps@mail.example
```

`$pattern` stands without quotes after `=~`. This gives the first address only.

## Usual mistakes

- **Without `-E`**, `+` and `{2,}` are ordinary characters for `grep`, and nothing is found.
- **`.+@.+`** takes the whole line, because a dot stands for any character, also a space.
- **`\w+@\w+\.\w+`** makes `berg+lamps@…` and `mail.shop.example` shorter: `\w` is only letters, digits and `_`.
