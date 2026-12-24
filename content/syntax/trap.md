---
title: "Trap: `trap '…' EXIT`"
description: Clean up temporary files and react to Ctrl+C or errors in a script, however it ends.
category: Script options
keywords: [cleanup on exit, delete temp files, catch ctrl+c, handle signal, on error, finally, SIGTERM, ERR trap]
related: [commands/trap, commands/mktemp, syntax/strict-mode, commands/kill, guides/script-template]
exercises: [clean-up-after-yourself, stop-gracefully]
setup: |
  printf 'desk 140\nlamp 25\n' > prices.txt
---

## Clean up, whatever happens

```run
cat > report.sh << 'EOF'
#!/bin/bash
set -euo pipefail

work=$(mktemp -d)
cleanup() {
  rm -rf "$work"
  echo "cleaned up"
}
trap cleanup EXIT

sort prices.txt > "$work/sorted"
grep sofa "$work/sorted"
echo "report finished"
EOF
bash report.sh; echo "exit status: $?"
```

```output
cleaned up
exit status: 1
```

There is no sofa, so `grep` failed and `set -e` stopped the script. The temporary folder was deleted all the same,
and the exit status is still that of `grep`.

`trap cleanup EXIT` says: when the script ends, run `cleanup`. It runs once, after the last line, after `exit`,
after an error with `set -e`, and in Bash also after Ctrl+C or `kill`. Only `kill -9` leaves no time for it.

Two things make this safe. The trap comes directly after `mktemp`, so there's never a folder without a trap. And
if `mktemp` fails, `set -e` stops the script before `rm` could run with an empty name.

## Know how it ended

At the start of the trap, `$?` is the exit status of the script. A longer script can then say what happened:

```run
cat > import.sh << 'EOF'
#!/bin/bash
finish() {
  status=$?
  (( status == 0 )) || echo "import failed, status $status" >&2
}
trap finish EXIT
exit 3
EOF
bash import.sh
```

```output
import failed, status 3
```

## Say where an error happened

`ERR` runs whenever a command fails, in the places where `set -e` would stop:

```run
cat > stock.sh << 'EOF'
#!/bin/bash
set -Eeuo pipefail
trap 'echo "line $LINENO: failed: $BASH_COMMAND" >&2' ERR
cp stock.csv backup.csv
EOF
bash stock.sh
```

```output
cp: cannot stat 'stock.csv': No such file or directory
line 4: failed: cp stock.csv backup.csv
```

`-E` makes functions and `$( )` use the same trap. The single quotes are needed: with double quotes, `$LINENO`
would be filled in when the trap is set.

## React to Ctrl+C or `kill`

For cleaning up, `EXIT` is enough. To do something else, name the signal: `INT` for Ctrl+C, `TERM` for `kill`. End
with `exit`, because otherwise the script goes on:

```run
cat > watch.sh << 'EOF'
#!/bin/bash
trap 'echo "stopped by Ctrl+C" >&2; exit 130' INT
echo "watching the orders"
kill -INT $$          # the same signal as Ctrl+C
echo "never printed"
EOF
bash watch.sh; echo "exit status: $?"
```

```output
watching the orders
stopped by Ctrl+C
exit status: 130
```

The customary exit status is 128 plus the number of the signal: 130 for `INT`, 143 for `TERM`.

Going on can also be what you want, up to a good point to stop:

```sh
stop=no
trap 'stop=yes' TERM              # only remember it

for file in *.jpg; do
  convert-photo "$file"
  [[ $stop == yes ]] && { echo "stopped after $file"; exit 143; }
done
```

While `convert-photo` runs, Bash waits, and runs the trap afterwards. So after `kill`, the current photo is still
finished. With Ctrl+C it usually isn't: that signal goes to every program in the foreground, `convert-photo` too.

## Usual mistakes

- **Two `trap … EXIT` lines.** The second replaces the first. Collect everything in one function.
- **`trap "rm $file" EXIT`** fills in `$file` now, not at the end, and breaks at spaces. Use single quotes or a
  function.
- **The trap is set too early.** If the script ends before `work` has a value, `rm -rf "$work"` gets an empty name.
- **`exit` in the `EXIT` trap** changes the exit status of the script. Leave it out, or pass the old status on.
- **A trap in a function** isn't local. `EXIT` counts for the whole script.

The names of the signals and how to remove a trap are on the page of the [`trap`](/commands/trap/) command.
