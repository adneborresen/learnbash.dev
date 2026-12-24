---
id: search-every-folder
title: Search every folder
module: many-files
concept: "Searching inside all files of a folder"
introduces: ["grep -r"]
reuses: [grep, "*", quoting]
check: answer
answer_label: "Name of the file"
expected_answer: "garden-fair.conf"
---

## Story

The summer sale ended in August. In December, customers still get 15 percent off with the code
`SUMMER15`. Kamal has removed the code from the settings for vouchers, but it keeps working. It must
be in some other settings file as well.

## Goal

The shop's program reads its settings from the files that end in `.conf`, somewhere in `~/shop` or the
folders in it. Exactly one of them still has the text `SUMMER15` in it. Enter the name of that file.

The code is also in many other files that aren't to blame: customers used it in their orders all
summer long.

Try what you know first, `grep SUMMER15 ~/shop/*`, and read the messages.

## Hint 1

`grep` doesn't look into folders unless you tell it to. Once it does, it finds far too much here. So
you also need a way to say which kind of file it should search.

## Hint 2

Three options work together:

- `-r` searches a folder and everything in it (recursive).
- `-l` prints only the names of the files with a match, once each, instead of all the lines.
- `--include='PATTERN'` searches only files with such a name.

## Hint 3

Run `grep -rl --include='*.conf' SUMMER15 ~/shop`. It prints one path. Enter the last part of it.

## Explanation

**`grep -r`** searches every file in a folder and in all folders below it. That's what you want when
you know a piece of text, but not where it is.

On a real project the result is often too long to read. Two options cut it down:

| Command | Result in this shop |
|---|---|
| `grep -r SUMMER15 ~/shop` | 254 lines, nearly all from the orders and the log |
| `grep -rl SUMMER15 ~/shop` | 60 names, each file once |
| `grep -rl --include='*.conf' SUMMER15 ~/shop` | 1 name |

`-l` answers "which files?" and leaves the lines out. Without it you see the lines, each with the name
of its file in front. `-n` adds the line number, which is handy when you want to open the file and
change something.

`--include` compares the pattern with the name of each file. `vouchers.conf.old` contains the code as
well, but its name doesn't end in `.conf`, so it isn't searched. `--exclude='*.log'` and
`--exclude-dir=logs` work the other way round.

The usual mistake is `grep -r SUMMER15 ~/shop/*.conf`. It looks right, but the shell replaces the
pattern before `grep` starts, and it only looks for `.conf` files directly in `~/shop`. There are
none, so you get `No such file or directory`. Give `-r` the **folder**, and the kind of file with
`--include`.

`find` and `grep` are easily mixed up: `find` looks for files by their name, size or age, `grep` looks
at what is **in** them.
