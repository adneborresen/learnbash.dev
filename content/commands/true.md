---
title: "true"
description: "Does nothing and always succeeds, for endless loops and for errors a script may ignore; false always fails, and the colon is a short form of true."
category: Shell built-ins
keywords: ["|| true", "while true", colon command, ":", "false", do nothing, no-op, empty function, infinite loop, ignore error, "exit status 0", boolean]
usage: "true"
options: []
related: [syntax/exit-status, syntax/and-or, syntax/while-loop, syntax/strict-mode, syntax/default-values]
exercises: [did-it-work, and-or, stop-at-the-first-error]
setup: |
  mkdir -p cache
  printf 'page\n' > cache/index.html
  printf 'desk lamp,29\noffice chair,89\n' > prices.csv
  printf 'old entry\n' > import.log
---

## Three commands that do nothing

```run
true; echo $?
false; echo $?
:; echo $?
```

```output
0
1
0
```

The number is the [exit status](/syntax/exit-status/): 0 means "it worked", everything else "it failed". `true` always works,
`false` never does. The colon `:` is a command as well, and does the same as `true`.

## A loop without an end

`while` runs a command and goes on as long as it succeeds. `true` always does:

```run
n=0
while true; do
  n=$((n + 1))
  echo "try $n"
  if [ "$n" -eq 3 ]; then break; fi
done
```

```output
try 1
try 2
try 3
```

You'll also see `while :; do`, which is the same. Such a loop needs a `break`, or somebody who presses Ctrl+C. Put a `sleep`
in it if it waits for something, or it keeps a processor core busy.

## Go on although a command failed

With `set -e` a script stops at the first failure. `|| true` says that this one may fail:

```run
cat > count.sh <<'END'
set -e
sofas=$(grep -c sofa prices.csv || true)
echo "sofas: $sofas"
END
bash count.sh
```

```output
sofas: 0
```

`grep` reports 1 when it finds nothing. That's no error here, so the script may go on.

## Why `|| true` hides errors

It accepts **every** failure, not only the one you thought of. Here the file name has a mistake in it:

```run
cat > count.sh <<'END'
set -e
sofas=$(grep -c sofa price.csv 2> /dev/null || true)
echo "sofas: $sofas"
END
bash count.sh
```

```output
sofas: 
```

Better ways, from best to worst:

- Ask for what you mean. `rm -f old.log` and `mkdir -p cache` don't fail when there's nothing to do.
- Deal with it: `if ! cp a b; then …`, or `cp a b || echo "no copy made" >&2`.
- Accept one status only. For `grep`, 1 means "nothing found" and 2 is a real error:
  `grep -c sofa prices.csv || [ $? -eq 1 ]`.
- `|| true`, with a comment that says why. Leave the error messages visible.

## A place that needs a command

Bash wants at least one command between `then` and `fi`, or in a function. A comment isn't one. The colon fills the gap:

```run
for file in cache/*; do
  case $file in
    *.html) : ;;
    *) echo "unexpected: $file" ;;
  esac
done
send_mail() { :; }
send_mail ada@example.com && echo "done"
```

```output
done
```

A function that does nothing is handy in a test, where the real one would send something.

## Stop if a variable is missing

Bash fills in the arguments of `:` like those of any other command, and then ignores them. So the braces can do their work:
stop with a message, or [store a default](/syntax/default-values/).

```run
cat > backup.sh <<'END'
#!/bin/bash
: "${BACKUP_DIR:?tell me where the copy should go}"
: "${KEEP:=7}"
echo "copy to $BACKUP_DIR, keep $KEEP"
END
bash backup.sh
BACKUP_DIR=/mnt/copies bash backup.sh
```

```output
backup.sh: line 2: BACKUP_DIR: tell me where the copy should go
copy to /mnt/copies, keep 7
```

## Empty a file

`: > import.log` empties the file, or creates it. The colon produces no output, and `>` replaces the contents
with that. There is no undo.

```run
: > import.log
wc -c import.log
```

```output
0 import.log
```

## Usual mistakes

- **`if [ false ]; then`** is always true. The brackets only see a word that isn't empty. Without brackets it works:
  `if false; then`.
- **A variable as a yes or no.** `debug=false; if $debug; then` runs the contents of the variable as a command. `debug=no`
  gives `no: command not found`, and an empty `debug` counts as true. Compare instead: `if [[ $debug == true ]]; then`.
- **`cmd || true` before `$?`.** The status is then always 0. To keep it, write
  `status=0; cmd || status=$?`.
- **The colon as a comment.** `: see $(date)` runs what is inside. For comments use `#`.
