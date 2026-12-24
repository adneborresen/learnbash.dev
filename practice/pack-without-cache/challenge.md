---
id: pack-without-cache
title: Pack without the cache
kind: drill
level: Medium
topics: [archives]
check: state
---

## Task

A new colleague needs a copy of the project `~/webshop`. Most of it is rubbish that the programs
make again by themselves, so leave that out.

Make `~/webshop.tar.gz`, a compressed archive. Unpacking it anywhere must give one folder `webshop`
with everything that is in the project now, except

- folders called `cache`, wherever they are in the project, and all they contain
- files whose names end in `.tmp`

Everything else has to be in it: hidden files, empty folders, and files that only have "cache" or
"tmp" somewhere in their name. `~/webshop` itself stays as it is.

## Hint 1

You don't need a cleaned-up copy first: the program that makes the archive can leave things out.
Before you check, list what is in the archive, and look at the beginning of the paths too.

## Hint 2

`tar` leaves out what fits `--exclude=PATTERN`, and you can give the option more than once. Put a
pattern with a `*` in quotes. Start in the folder that contains `webshop`, so that the paths begin
with `webshop/`.

## Explanation

```sh
cd
tar -czf webshop.tar.gz --exclude=cache --exclude='*.tmp' webshop
```

`-c` creates an archive, `-z` compresses it with gzip and `-f` names the file. `--exclude=cache`
leaves out everything called exactly `cache`, at any depth. When that is a folder, `tar` doesn't
even look inside. The pattern has to fit a whole name, so `cache-rules.conf` stays, and so does
`notes.tmp.txt`. With a slash at the end, `--exclude=cache/`, it fits nothing at all.

The options have to come before `webshop`, because `--exclude` only affects what is named after it.
At the end of the line it `has no effect`, as `tar` says itself.

The quotes around `'*.tmp'` keep the pattern for `tar`. Without them it usually works too, because
the shell finds no file that begins with `--exclude=` and leaves the text alone, but that is luck.

`tar` stores the paths the way you write them. With `tar -czf webshop.tar.gz ~/webshop` they would
begin with `home/learner/webshop/`, and your colleague would get those three folders. If you don't
want to change folders yourself, `-C` does it for `tar`:

```sh
tar -czf ~/webshop.tar.gz -C ~ --exclude=cache --exclude='*.tmp' webshop
```

`webshop/*` at the end is another common mistake: the shell's `*` leaves out hidden files such as
`.htaccess`.

`tar -tzf webshop.tar.gz` lists an archive without unpacking it. Do that every time. It takes a
second, and it shows both what is missing and what shouldn't be there.
