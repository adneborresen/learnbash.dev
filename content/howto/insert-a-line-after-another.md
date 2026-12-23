---
title: How do I insert a line after another line in a file?
description: Add a line below or above the line that contains a word, with sed or awk, also only once, indented, or from a variable.
category: Text and variables
keywords: [insert line after match, append line after pattern, sed insert before, add line below, "sed a", "sed i", insert text in the middle of a file, first match only, insert at line number]
related: [commands/sed, howto/add-a-line-at-the-top, howto/add-a-line-once, howto/variable-in-sed-or-awk, guides/linux-and-macos]
exercises: [only-some-lines, edit-the-file-itself, rows-that-match]
setup: |
  printf '[web]\nweb01\nweb02\n\n[db]\ndb01\n' > servers.ini
  printf 'db02\ndb03\n' > new.txt
  cat > site.conf <<'XSETUPX'
  server {
      listen 80;
      server_name shop.example;
  }
  server {
      listen 80;
      server_name help.shop.example;
  }
  XSETUPX
---

```run
sed '/^web02$/a web03' servers.ini
```

```output
[web]
web01
web02
web03

[db]
db01
```

Between the slashes is the line to look for: `^` is its beginning, `$` its end. `a` (append) puts the text below it. `i`
(insert) puts it above: `sed '/^web01$/i web00'`.

This only shows the result. If it's right, change the file with `-i.bak`, which keeps the old one as `servers.ini.bak`:

```run
sed -i.bak '/^web02$/a web03' servers.ini
diff servers.ini.bak servers.ini
```

```output
3a4
> web03
```

When you know the number of the line, write it in place of the pattern: `sed '3a web03'`.

## With spaces at the beginning

`sed` skips the spaces after `a`. A backslash keeps them:

```run
sed '/server_name help/a\    root /srv/help;' site.conf | tail -n 5
```

```output
server {
    listen 80;
    server_name help.shop.example;
    root /srv/help;
}
```

## Only after the first match

`sed` adds the line after **every** match. `awk` can count them:

```run
awk '{ print } /listen/ && !n++ { print "    listen 443 ssl;" }' site.conf
```

```output
server {
    listen 80;
    listen 443 ssl;
    server_name shop.example;
}
server {
    listen 80;
    server_name help.shop.example;
}
```

`{ print }` prints each line. `!n++` is true only for the first match, because `n` is no longer 0 after it. To put the
new line above, move `{ print }` to the end. `awk` doesn't change the file: write to a new one, and then
`mv site.new site.conf`.

## Several lines

`r` reads them from a file:

```run
sed '/^db01$/r new.txt' servers.ini | tail -n 4
```

```output
[db]
db01
db02
db03
```

## The line is in a variable

For a plain word, double quotes are enough: `sed "/^web02\$/a $name" servers.ini`. The backslash keeps the `$` for `sed`.

Backslashes in the value would be changed that way. `awk` can take the value as it is from the environment:

```run
new='    root /srv/shop;  # was C:\new'
new="$new" awk '{ print } /name shop/ { print ENVIRON["new"] }' \
  site.conf | head -n 5
```

```output
server {
    listen 80;
    server_name shop.example;
    root /srv/shop;  # was C:\new
}
```

## On a Mac

The `sed` there wants a backslash and a line break after `a` and `i`, and says `expects \ followed by text`. The `awk`
lines work on both systems.

## Usual mistakes

- **Nothing was added.** If no line matches, `sed` changes nothing and reports no error. Check first with
  `grep -q '^web02$' servers.ini`.
- **The line is there twice**, because the script ran twice. See
  [How do I add a line to a file only once?](/howto/add-a-line-once/)
- **`sed '/web02/a web03; s/web/www/'`** adds all of it as text: `a` takes the rest of the line. Give the second command
  its own `-e`.
- **``expected \ after `a', `c' or `i'``** also appears when the variable with the new line is empty.
