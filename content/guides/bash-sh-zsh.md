---
title: "Bash, sh and zsh: what's the difference?"
description: "Which shell your script really runs in, what only works in Bash, what zsh does differently, and which one to choose."
category: Understand the shell
keywords: [sh vs bash, zsh vs bash, dash, posix shell, bashism, macos zsh, which shell, portable script, bad substitution, difference between sh and bash, "Syntax error: Bad for loop variable"]
related: [syntax/shebang, guides/terminal-shell-bash, errors/unexpected-token, errors/bad-substitution, guides/open-a-terminal, guides/bash-versions, guides/scripts-in-containers-and-ci]
exercises: [save-your-commands]
setup: |
  cat > sizes.sh <<'EOF'
  #!/bin/bash
  sizes=(small medium large)
  echo "There are ${#sizes[@]} sizes, the last is ${sizes[2]}"
  EOF
  chmod +x sizes.sh
---

A shell reads commands and runs them. There are many, and they understand mostly the same language.
A script that uses the rest only works in the shell it was written for.

| Shell | What it is |
|---|---|
| `sh` | Not one program but a standard, called POSIX. Every Unix system has something called `sh` that follows it |
| Bash | `sh` and much more: arrays, `[[ ]]`, `{1..9}`. The usual shell on Linux |
| zsh | Close to Bash, with more comfort at the prompt. The usual shell on macOS |
| dash, BusyBox | Small and fast versions of `sh` |

## What is `sh` on this machine?

`/bin/sh` is only a link. `readlink -f` shows where it leads:

```run
readlink -f /bin/sh
```

```output
/bin/busybox
```

Here it's BusyBox. On Debian and Ubuntu it's dash, on Fedora, Arch and macOS it's Bash in a mode
that imitates `sh`. So the same script can work as `sh` on one system and fail on another.

## Who decides which shell runs a script?

The first line, if you start the script by its name. If you start a shell and give it the script,
that shell runs it, and the first line is only a comment:

```run
./sizes.sh
bash sizes.sh
sh sizes.sh
```

```output
There are 3 sizes, the last is large
There are 3 sizes, the last is large
sizes.sh: line 2: syntax error: unexpected "("
```

`sizes.sh` is written for Bash, and says so. `sh sizes.sh` overrules that. The ending `.sh` in the
name plays no role.

Get used to `./script.sh` or `bash script.sh`. If instructions tell you to type `sh script.sh`, look
at the first line first.

## What only works in Bash

People call these *bashisms*. If your script begins with `#!/bin/sh`, avoid them:

| Bash | In `sh` |
|---|---|
| `[[ $a == b* ]]` | `case $a in b*) … ;; esac` |
| `[[ $a == b ]]` | `[ "$a" = b ]`, with one `=` |
| `(( n > 5 ))` | `[ "$n" -gt 5 ]` |
| `a=(x y z)` | No arrays. Use `set -- x y z` and `"$@"` |
| `{1..5}` | `$(seq 5)`, or a `while` loop |
| `for ((i = 0; i < 3; i++))` | A `while` loop. dash says `Syntax error: Bad for loop variable` |
| `${v//old/new}`, `${v^^}` | `sed`, `tr` |
| `<<< "text"` | `printf '%s\n' "text" \|` |
| `<(command)` | A temporary file |
| `&> file` | `> file 2>&1` |
| `source file` | `. ./file` |
| `function f { … }` | `f() { … }` |
| `echo -e 'a\nb'` | `printf 'a\nb\n'` |
| `read -p 'Name? ' n` | `printf 'Name? '; read -r n` |

Some of these work in some versions of `sh`. BusyBox knows `[[ ]]`, for example, and dash doesn't.
Others give no error, but another result:

```run
bash -c 'echo {1..3}'
sh -c 'echo {1..3}'
```

```output
1 2 3
{1..3}
```

What both have in common is a lot: variables, `if`, `for`, `while`, `case`, functions,
pipes, redirections, `$( )`, `$(( ))`, `${v:-default}`, `${v%.*}`. For many scripts that's enough.

`checkbashisms` (in the Debian package `devscripts`) and [ShellCheck](/guides/test-your-scripts/)
find what doesn't belong in an `sh` script.

## What zsh does differently

For single commands you'll hardly notice a difference. In scripts, and in lines copied from the web,
these matter:

| | Bash | zsh |
|---|---|---|
| First item of an array | `${a[0]}` | `${a[1]}` |
| `$file` with a space in it, unquoted | Two words | One word |
| A wildcard that matches nothing | Stays as it is | An error: `no matches found` |
| `#` comment at the prompt | Works | An error, until `setopt interactivecomments` |
| `read -p 'Name? ' n` | Prints the question | Means something else. Write `read 'n?Name? '` |
| Settings | `~/.bashrc` | `~/.zshrc` |
| Help for a built-in | `help cd` | `man zshbuiltins` |

The third row surprises people most: `curl https://shop.test/list?page=2` works in Bash and fails in
zsh, because `?` is a wildcard. Put web addresses in quotes, then they work in both.

A script that begins with `#!/usr/bin/env bash` runs in Bash, also when you start it from zsh. So
you can type in zsh and write scripts for Bash.

## Versions of Bash

```run
echo "${BASH_VERSINFO[0]}"
```

```output
5
```

| Since | New |
|---|---|
| 4.0 (2009) | `declare -A`, `mapfile`, `${v^^}`, `**`, `&>>` |
| 4.3 (2014) | `declare -n`, `${a[-1]}` in assignments, `wait -n` |
| 4.4 (2016) | `${v@Q}`, `mapfile -d` |
| 5.0 (2019) | `$EPOCHSECONDS`, `$EPOCHREALTIME` |
| 5.3 (2025) | `${ command; }`, the output of a command without a new process |

The guide about [versions of Bash](/guides/bash-versions/) has the whole list, and which system comes with which.

macOS still ships 3.2, from before all of these. If your script needs more, say so at the start:

```run
cat > needs4.sh <<'END'
#!/usr/bin/env bash
if (( BASH_VERSINFO[0] < 4 )); then
  echo "This script needs Bash 4 or later, this is $BASH_VERSION" >&2
  exit 1
fi
declare -A price=([lamp]=30)
echo "A lamp costs ${price[lamp]}"
END
bash needs4.sh
```

```output
A lamp costs 30
```

## Which one should I use?

- **For typing**: whatever your system gives you. If you like the comfort of zsh or fish, use it.
- **For your scripts**: Bash. It's on nearly every server, and arrays, `[[ ]]` and `pipefail`
  prevent real mistakes. Begin with `#!/usr/bin/env bash` or `#!/bin/bash`.
- **For scripts that must run everywhere**, such as in small containers (Alpine has no Bash unless
  you install it), at system start or in an installer: `#!/bin/sh`, and only what the standard has.
  Test them with dash.
- **For long programs**: when a script needs nested data, or grows beyond a few hundred lines, a
  language such as Python is easier to keep correct.

## Usual mistakes

- **`#!/bin/sh` at the top of a Bash script.** It works on your computer and fails on Ubuntu with
  `Bad substitution` or `Syntax error: "(" unexpected`. Change the first line.
- **A script copied into a cron job or a container** that starts it with `sh`. Same symptom, same
  cause.
- **`$SHELL` to find out which shell is running a script.** It says which one you log in with. Test
  `$BASH_VERSION`: it's empty in other shells.
