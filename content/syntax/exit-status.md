---
title: "Exit status: `$?`"
description: "The number every command leaves behind: 0 means it worked, anything else means it didn't."
category: Basics
keywords: [return code, exit code, error code, check if a command succeeded, did it work, "127", "126", "137", "130", exit code of the last command, exit code of a pipe]
related: [syntax/if, syntax/and-or, commands/exit, syntax/strict-mode, syntax/special-variables]
exercises: [did-it-work, say-when-it-fails, retry]
setup: |
  printf 'lamp 24\ndesk 180\n' > prices.txt
---

## Look at it

Every command ends with a number that says how it went. `$?` is the number of the last one.

```run
grep lamp prices.txt
echo $?
grep chair prices.txt
echo $?
```

```output
lamp 24
0
1
```

0 is success. Every other number, up to 255, is some kind of failure. It's this way round because there's
one way to succeed and many to fail.

## Act on it

You rarely need the number itself. `if`, `&&` and `||` look at it for you:

```run
if grep -q lamp prices.txt; then echo "we sell lamps"; fi
grep -q chair prices.txt || echo "no chairs"
```

```output
we sell lamps
no chairs
```

## What the numbers mean

Each program decides, and its manual page has a section called "Exit status". `grep` uses 1 for "nothing
found" and 2 for a real error. Some numbers mean the same everywhere:

| Number | Meaning |
|---|---|
| 0 | It worked |
| 1 | It failed (or, for tests and comparisons: no) |
| 2 | Often: wrong options or arguments |
| 126 | The file was found but can't be run |
| 127 | Command not found |
| 128 + n | Ended by signal number n |

So 130 (128 + 2) is a program stopped with Ctrl+C, 137 (128 + 9) one that was killed by force, often because
the memory was full, and 143 (128 + 15) one that was asked to stop with `kill`.

## In your own script

`exit` ends the script with the number you give it. Without it, the script's status is that of its last
command.

```run
cat > check-price.sh <<'END'
#!/bin/bash
if ! grep "^$1 " prices.txt; then
  echo "no price for $1" >&2
  exit 1
fi
END
bash check-price.sh chair; echo "status: $?"
bash check-price.sh desk; echo "status: $?"
```

```output
no price for chair
status: 1
desk 180
status: 0
```

In a function, use `return` instead: `exit` would end the whole script.

## Keep it for later

`$?` changes with every command, also with `echo`. Copy it at once if you need it more than once:

```run
grep chair prices.txt
status=$?
echo "grep is done"
echo "its status was $status"
```

```output
grep is done
its status was 1
```

## Usual mistakes

- **Asking twice.** `cmd; if [ $? -eq 0 ]; then` works, but one inserted line in between breaks it. Write
  `if cmd; then`.
- **A pipeline** has the status of its last command. `grep x missing.txt | sort` succeeds. In scripts,
  `set -o pipefail` changes that. `"${PIPESTATUS[@]}"` holds the status of every part.
- **`local x=$(cmd)`** has the status of `local`, which is 0. Write `local x` first, then `x=$(cmd)`.
- **A count as exit status.** After 255 comes 0 again: `exit 256` reports success. Print the count
  instead.
