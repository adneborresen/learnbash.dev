---
title: "Subshell: `( … )`"
description: Runs commands in a copy of the shell. What they change, such as the folder or a variable, is gone afterwards.
category: Basics
keywords: [round brackets, parentheses, child shell, variable lost, temporary cd, group commands]
related: [syntax/command-group, syntax/command-substitution, syntax/pipe, syntax/variables, syntax/process-substitution]
exercises: []
setup: |
  mkdir -p site/images
  touch site/index.html site/images/lamp.png site/images/desk.png
---

## Change something for a moment

Commands in round brackets run in a copy of the shell. A `cd` in there doesn't move you:

```run
(cd site/images && ls)
pwd
```

```output
desk.png  lamp.png
/home/learner
```

The copy has everything your shell has: variables, functions, the current folder. When the brackets close, the
copy ends, and its changes to these are gone. Files that it created or deleted aren't restored. That's useful
for settings that should apply to a few commands only. Here `umask 077` makes new files private:

```run
(umask 077; touch private.txt)
touch normal.txt
stat -c '%A %n' private.txt normal.txt
```

```output
-rw------- private.txt
-rw-r--r-- normal.txt
```

## Variables don't come back

```run
count=1
(count=2; echo "inside: $count")
echo "outside: $count"
```

```output
inside: 2
outside: 1
```

To get a result out, print it and catch it with [`$(…)`](/syntax/command-substitution/).

## `exit` only leaves the brackets

```run
(echo "checking"; exit 3)
echo "still here, status $?"
```

```output
checking
still here, status 3
```

Scripts often get this wrong: `cd /srv || (echo "no folder"; exit 1)` prints the message and goes on. Use
braces there: `cd /srv || { echo "no folder"; exit 1; }`.

## One output, one input

Like braces, the brackets make one unit that can be redirected or piped:

```run
(echo "Pages and pictures:"; find site -type f | sort) > list.txt
cat list.txt
```

```output
Pages and pictures:
site/images/desk.png
site/images/lamp.png
site/index.html
```

If you only want to group and don't need the copy, use [`{ …; }`](/syntax/command-group/).

## Subshells you don't see

Bash also makes a copy of itself for

- each part of a [pipe](/syntax/pipe/),
- [`$(…)`](/syntax/command-substitution/) and [`<(…)`](/syntax/process-substitution/),
- a group, loop or function that runs in the [background](/syntax/background/) with `&`.

This explains the most common surprise with loops:

```run
total=0
printf '%s\n' 3 4 | while read -r n; do total=$((total + n)); done
echo "$total"
```

```output
0
```

The loop added up in its own copy. Keep it out of the pipe with a redirection:

```run
while read -r n; do total=$((total + n)); done < <(printf '%s\n' 3 4)
echo "$total"
```

```output
7
```

## Usual mistakes

- **Setting variables in brackets** and looking for them afterwards. Use `{ …; }`.
- **Two brackets.** `((` begins a calculation: `((count + 1))`. If a subshell has to start with another one,
  leave a space: `( (cd site; ls) | sort )`.
- **Taking it for a new shell.** `bash -c '…'` starts a fresh program that only sees
  [exported variables](/syntax/environment-variables/). A subshell sees all of them.
