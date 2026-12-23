---
title: "Semicolon: `;`"
description: Separates commands on one line. The next one runs after the one before, whether that worked or not.
category: Basics
keywords: [several commands on one line, run two commands, separate commands, one-liner, ";;"]
related: [syntax/and-or, syntax/exit-status, syntax/command-group, errors/unexpected-token]
exercises: []
setup: |
  mkdir -p site
  touch site/index.html site/style.css
---

## Several commands on one line

A semicolon ends a command the way a new line does. Bash runs the commands from left to right and waits
for each to finish.

```run
mkdir -p drafts; touch drafts/news.txt; ls drafts
```

```output
news.txt
```

## The next one always runs

A failure doesn't stop the rest:

```run
cd sites; ls
```

```output
-bash: cd: sites: No such file or directory
drafts  site
```

The folder is called `site`, so `cd` failed, and `ls` listed the folder you were still in. With `rm *` in
place of `ls` this would have been an accident. Use `&&` when the next command only makes sense if the
one before worked:

```run
cd sites && ls
```

```output
-bash: cd: sites: No such file or directory
```

More about `&&` and `||` on [their page](/syntax/and-or/).

## In `if` and loops

`then` and `do` start a new command, so they need a new line or a semicolon before them. These two are the
same:

```run
if [ -d site ]; then echo "there"; fi
if [ -d site ]
then
  echo "there"
fi
```

```output
there
there
```

```run
for page in home shop contact; do echo "$page.html"; done
```

```output
home.html
shop.html
contact.html
```

After `then`, `do` and `else` there's no semicolon.

## `;;` and `\;`

`;;` is something else: it ends a branch of [`case`](/syntax/case/). And in `find … -exec … \;` the
semicolon belongs to `find`. The backslash keeps Bash from taking it for the end of the command.

```run
find site -name '*.html' -exec basename {} \;
```

```output
index.html
```

## Usual mistakes

- **``syntax error near unexpected token `;'``**: there's no command before the semicolon, as in `& ;`,
  `then ;` or a line that begins with one. `&` already separates commands: `sleep 5 & echo next`.
- **The exit status** of `a; b` is that of `b`. Whether `a` failed is lost.
- **A semicolon in a text or address** ends the command there. Quote it: `echo "red; blue"`.
- **A semicolon at the end of every line**, as in other languages, does no harm, but nobody writes it.
