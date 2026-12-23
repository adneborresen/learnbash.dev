---
title: make
description: Runs the tasks written down in a project's Makefile, such as make test, and builds only what has changed.
category: Disk and system
keywords: [makefile, build project, run tasks, missing separator, "make install", "no rule to make target", phony, task runner, compile]
usage: make [OPTION]... [TARGET]... [NAME=VALUE]...
options:
  - flags: ["-n", "--dry-run", "--just-print", "--recon"]
    text: Show the commands that would run, without running them.
  - flags: ["-C", "--directory"]
    arg: FOLDER
    text: Go to this folder first and use the Makefile there.
  - flags: ["-f", "--file", "--makefile"]
    arg: FILE
    text: Read this file instead of Makefile.
  - flags: ["-j", "--jobs"]
    arg: NUMBER
    text: Run this many commands at the same time; without a number, as many as possible.
  - flags: ["-s", "--silent", "--quiet"]
    text: Don't print each command before it runs.
  - flags: ["-B", "--always-make"]
    text: Build everything, also what is up to date.
  - flags: ["-k", "--keep-going"]
    text: After an error, go on with everything that doesn't depend on it.
  - flags: ["-i", "--ignore-errors"]
    text: Go on after commands that fail.
related: [guides/bigger-scripts, guides/scripts-in-containers-and-ci, commands/git, syntax/variables, guides/build-from-source]
exercises: []
---

`make` isn't on this practice machine, so the output here comes from another one, with GNU Make 4.

## Run a project's tasks

If a project has a file called `Makefile`, go to its folder and type `make` and the name of a task:

```sh
make test
```

```
cat src/main.css src/print.css > site.css
./check-links.sh
no broken links
```

`make` prints each command before it runs it, so you see what happens. `make` alone runs the first task in the file.

Which tasks are there? Pressing Tab after `make` shows them on many systems. Otherwise, look into the file:

```sh
grep -E '^[a-z][a-zA-Z0-9_.-]*:' Makefile
```

```
site.css: src/main.css src/print.css
test: site.css
clean:
deploy: test
```

Before you run something unknown, look at what it would do. `-n` only prints the commands:

```sh
make -n deploy
```

```
./check-links.sh
rsync -a site.css web01:/srv/www/
```

That isn't a protection against a file you don't trust: commands in `$(shell …)` and lines that begin with `+` run even
with `-n`. Read such a file first.

## Read a Makefile

This is the file from the examples:

```
.PHONY: test clean deploy

site.css: src/main.css src/print.css
	cat src/main.css src/print.css > site.css

test: site.css
	./check-links.sh

clean:
	rm -f site.css

deploy: test
	rsync -a site.css web01:/srv/www/
```

- **Before the colon** is the *target*: the file that is made, or the name of a task.
- **After the colon** is what it needs. `deploy` needs `test`, and `test` needs `site.css`, so `make deploy` does all
  three in the right order, and stops when one fails.
- **The lines below** are the commands. Each begins with a **tab**, not with spaces.
- **`.PHONY`** lists the names that are tasks and not files.

## Only what has changed

`make` compares dates. If `site.css` is newer than both files it's made from, there's nothing to do:

```sh
make site.css
```

```
make: 'site.css' is up to date.
```

Once somebody changes `src/main.css`, the next `make site.css` runs the command again. That's what `make` was invented
for: a large program is compiled in seconds when only one file is different. `make -B` builds everything anyway.

## Variables

```
PORT ?= 8080

serve:
	python3 -m http.server $(PORT)
```

`make serve` uses 8080, `make serve PORT=9090` another port for this once. In a Makefile, variables are written
`$(NAME)`.

## What's different from a script

- **Each line runs in a shell of its own.** A `cd` is forgotten on the next line. Join them:
  `cd src && ls`.
- **A `$` for the shell is written `$$`**: `for f in src/*; do echo "$$f"; done`, all on one line.
- **The shell is `sh`**, not Bash. For [Bash's own features](/guides/bash-sh-zsh/), put `SHELL := /bin/bash` at the top.
- **`@` in front of a command** keeps `make` from printing it, and `-` lets it fail without stopping.

If a task gets longer than a few lines, put it into a script and let the Makefile call it, like `check-links.sh` above.

## Install a program from its source

You'll meet these lines in many instructions:

```sh
./configure
make
sudo make install
```

The first looks at your system and writes the Makefile, the second compiles, the third copies the result, usually to
`/usr/local`. Updates and removal are then up to you, so take the package of your system if there is one. The whole way, with its
usual errors: [install a program from its source](/guides/build-from-source/).

## Usual mistakes

- **"missing separator. Stop."** A command line begins with spaces instead of a tab. Many editors insert spaces when
  you press Tab. The message has the line's number, and `cat -A Makefile` shows a real tab as `^I`.
- **"No rule to make target 'tset'. Stop."** There's no such task: a typo, or you're in the wrong folder. If it
  names a file, that file is missing, and nothing says how to make it.
- **"No targets specified and no makefile found."** There's no Makefile here. `ls` and `cd` first.
- **"'test' is up to date", but nothing ran.** There's a file or folder called `test`. Add the name to `.PHONY`.
- **"Error 1" or "Error 127" at the end** is only the exit status of the command. The reason stands in the lines above it;
  127 means that a [command wasn't found](/errors/command-not-found/), which `make` often calls "No such file or
  directory".
- **"command not found"**: on Debian and Ubuntu, `sudo apt install make`, or `build-essential` to get a compiler as well.
