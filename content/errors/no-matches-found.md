---
title: "no matches found"
description: zsh took a ?, * or [ ] in your command for a wildcard and found no such file. Put the address or the pattern in quotes.
category: Running commands
keywords: ["zsh: no matches found", "zsh curl question mark in url", "zsh wget url", "pip install brackets zsh", "zsh git reset HEAD^", "zsh scp wildcard", "bash: no match", "ls: No match", "No matches for wildcard", "zsh wildcard error", "zsh disable globbing"]
related: [syntax/glob, syntax/quoting, guides/bash-sh-zsh, errors/paths-must-precede-expression, howto/which-shell-am-i-using]
exercises: [the-interns-logs, match-one-character]
setup: |
  mkdir -p export
  printf 'lamp;4\n' > export/stock.txt
  mkdir -p /srv/shop
  printf 'page 2: desks, chairs\n' > /srv/shop/list
  start_web_server /srv/shop 8080
---

## What it means

```
% curl https://shop.test/list?page=2
zsh: no matches found: https://shop.test/list?page=2
```

The message comes from the shell, and `curl` was never started. zsh is the usual shell on a Mac. For it, `?`, `*` and
`[ ]` are wildcards, which stand for the names of files. It looked for a file that fits, found none, and stopped.
(This practice machine runs Bash, which does something else, so the messages of zsh are only shown.)

## Put it in quotes

```sh
curl 'https://shop.test/list?page=2'
```

Inside single quotes, no character has a special meaning. That's right in every shell, so get used to it for web
addresses. Bash needs it too, as soon as there is an `&` in the address.

These are the usual places:

| You typed | Write |
|---|---|
| `wget https://shop.test/list?page=2` | `wget 'https://shop.test/list?page=2'` |
| `pip install fastapi[standard]` | `pip install 'fastapi[standard]'` |
| `pip install -e .[dev]` | `pip install -e '.[dev]'` |
| `find . -name *.csv` | `find . -name '*.csv'` |
| `grep -r total --include=*.csv .` | `grep -r total --include='*.csv' .` |
| `scp ada@web01:/srv/export/*.csv .` | `scp 'ada@web01:/srv/export/*.csv' .` |
| `jq .orders[] orders.json` | `jq '.orders[]' orders.json` |
| `apt list php*` | `apt list 'php*'` |
| `git reset HEAD^` | `git reset 'HEAD^'`, or `HEAD~1` |

In all of them, the pattern isn't meant for your shell. `find` and `grep` want to compare names themselves, and the files
for `scp` are on the other machine. The last one happens only with the setting `extendedglob`, which gives `^` a meaning
too. Some collections of settings for zsh switch it on.

## You did mean files

Then there are none here with such a name:

```
% rm *.log
zsh: no matches found: *.log
```

Look where you are and what's there, with `pwd` and `ls`. A wildcard counts capital letters (`*.jpg` doesn't find
`LAMP.JPG`), and doesn't look into folders below this one.

`rm -f *.log` fails as well, although `-f` should ignore missing files: `rm` isn't even started. In zsh, `(N)` behind a
pattern means "nothing, if there's nothing":

```sh
rm -f *.log(N)
for file in *.csv(N); do echo "$file"; done
```

## What Bash does instead

When no file fits, Bash hands the pattern over as you typed it. So the same line works there without quotes:

```run
curl http://localhost:8080/list?page=2
```

```output
page 2: desks, chairs
```

It's only luck, though: if a file fits by chance, Bash puts in its name. And if you did mean files, the complaint comes
from the command instead of the shell:

```run
cd export
ls *.csv
```

```output
ls: cannot access '*.csv': No such file or directory
```

A loop runs once, with the pattern as if it were a name:

```run
for file in *.csv; do echo "reading $file"; done
```

```output
reading *.csv
```

`shopt -s failglob` makes Bash as strict as zsh. `nullglob` puts in nothing, which is right for loops:

```run
shopt -s failglob
ls *.csv
shopt -u failglob
shopt -s nullglob
for file in *.csv; do echo "reading $file"; done
shopt -u nullglob
```

```output
-bash: no match: *.csv
```

[Wildcards](/syntax/glob/) has more about both. In tcsh, the message is `ls: No match.`, in fish
`No matches for wildcard`.

## Switch it off in zsh

For one command, `noglob` in front leaves all wildcards alone:

```sh
noglob curl https://shop.test/list?page=2
```

For a command that you often give such things, make it permanent in `~/.zshrc`:

```sh
alias curl='noglob curl'
alias pip='noglob pip'
```

Then `*` no longer works for these commands. That's hardly a loss here, but don't do it for `scp` or `rsync`, which also
need the names of files on your side.

`setopt nonomatch` in the same file makes zsh behave like Bash everywhere. It ends the messages. It also hides typing
mistakes: `find . -name *.csv` works again, until [there are two such files](/errors/paths-must-precede-expression/)
in the folder.

## Usual mistakes

- **Only the part with the `?` left out.** `curl https://shop.test/list` asks for another page.
- **Double quotes around an address with `$`.** In `"…?price=$5"`, the shell puts in a value for `$5`. Single quotes
  leave it alone.
- **A command from the web that works for everybody else.** It was written for Bash. After typing `bash`, it works for
  you too, but the quotes are less effort.
