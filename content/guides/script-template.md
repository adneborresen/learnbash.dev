---
title: A template for Bash scripts
description: "A starting point for scripts that other people run too: strict mode, help text, options, error messages, clean-up, and why each part is there."
category: Write better scripts
keywords: [bash boilerplate, script skeleton, script structure, usage message, main function, best practices, starter script]
related: [guides/strict-mode, guides/command-line-options, syntax/trap, guides/test-your-scripts, guides/pitfalls, guides/bash-or-python, guides/style-guide, guides/your-first-script]
exercises: [how-do-i-use-this, options-like-the-pros, clean-up-after-yourself, trustworthy-backup]
setup: |
  mkdir -p orders
  printf 'item,pieces\ndesk lamp,2\nbookend,5\n' > orders/monday.csv
  printf 'item,pieces\ndesk lamp,1\n' > orders/tuesday.csv
---

A script for yourself, once, needs no structure: write the lines and run them. A script that
somebody else starts, or that runs at night, should say how to use it, stop when something goes
wrong, and leave nothing behind. That's always the same code, so keep it in a template.

## The small version

For most scripts these few lines are enough:

```sh
#!/usr/bin/env bash
set -euo pipefail

if (( $# != 1 )); then
  echo "Usage: ${0##*/} FILE" >&2
  exit 2
fi

file=$1
```

## The full version

This script counts the pieces in the shop's order files. Everything apart from the marked part is
the template.

```run
cat > count-pieces <<'END'
#!/usr/bin/env bash
# Counts the ordered pieces in one or more CSV files.
set -Eeuo pipefail

usage() {
  cat <<TEXT
Usage: ${0##*/} [-v] [-o FILE] ORDERS.csv...

Counts the ordered pieces in one or more CSV files.

  -o FILE   write the result to FILE instead of the screen
  -v        say what is being done
  -h        show this help
TEXT
}

die() {
  printf '%s: %s\n' "${0##*/}" "$*" >&2
  exit 1
}

log() {
  if [[ -n $verbose ]]; then printf '%s\n' "$*" >&2; fi
}

cleanup() {
  rm -f "$tmp"
}

verbose=
output=
tmp=

main() {
  local option file pieces total=0

  while getopts 'o:vh' option; do
    case $option in
      o) output=$OPTARG ;;
      v) verbose=yes ;;
      h) usage; exit 0 ;;
      *) usage >&2; exit 2 ;;
    esac
  done
  shift $(( OPTIND - 1 ))
  if (( $# == 0 )); then usage >&2; exit 2; fi

  # --- the work of this script ---
  for file in "$@"; do
    [[ -r $file ]] || die "can't read $file"
    log "reading $file"
    pieces=$(awk -F, 'NR > 1 { sum += $2 } END { print sum + 0 }' "$file")
    total=$(( total + pieces ))
  done
  # -------------------------------

  if [[ -z $output ]]; then
    echo "$total"
    return
  fi
  trap cleanup EXIT
  tmp=$(mktemp "$output.XXXXXX")
  echo "$total" > "$tmp"
  mv -- "$tmp" "$output"
  log "wrote $output"
}

main "$@"
END
chmod +x count-pieces
```

Try it, first the way it's meant:

```run
./count-pieces orders/*.csv
./count-pieces -v -o total.txt orders/monday.csv
cat total.txt
```

```output
8
reading orders/monday.csv
wrote total.txt
7
```

Then the ways it isn't:

```run
./count-pieces orders/sunday.csv
./count-pieces -x 2>&1 | head -n 2
```

```output
count-pieces: can't read orders/sunday.csv
./count-pieces: illegal option -- x
Usage: count-pieces [-v] [-o FILE] ORDERS.csv...
```

## What each part is for

### The first lines

`#!/usr/bin/env bash` runs the first Bash in the `PATH`, which works on every system. `#!/bin/bash`
is fine if your scripts only run on Linux. The comment below says what the script is for, for the
person who finds it in two years.

`set -Eeuo pipefail` makes the script stop at errors instead of carrying on. The guide to [strict
mode](/guides/strict-mode/) explains each letter, and where it doesn't help.

### usage

Printed for `-h`, and when the arguments are wrong. The difference matters: help that was asked for
is a result, so it goes to standard output with exit status 0. After a mistake it goes to standard
error, with status 2, which is the custom for "called wrongly".

`${0##*/}` is the script's own name without the folder. If somebody renames the script, the text is
still right.

### die and log

Messages go to standard error (`>&2`), so they never end up in the result:

```run
sum=$(./count-pieces -v orders/*.csv)
echo "The result is $sum"
```

```output
reading orders/monday.csv
reading orders/tuesday.csv
The result is 8
```

Say what failed and with what: `can't read orders/sunday.csv`, not `error`.

`log` uses a full `if`. The shorter `[[ -n $verbose ]] && printf …` would make the function fail
when `verbose` is empty, and with `set -e` a failing function ends the script.

### main

All the work is in a function, and the last line calls it. That has three advantages. Functions can
be in any order, because all of them are known before `main` runs. Variables can be `local`. And
Bash has read all the work before it starts, so it isn't disturbed if somebody saves a new version
of the file meanwhile. (Afterwards it goes on reading, and would run what the new version has below
the last line. `main "$@"; exit` rules that out too.)

`main "$@"` passes the arguments on, each one whole.

### The clean-up

`trap cleanup EXIT` runs `cleanup` however the script ends: normally, after an error, or with
Ctrl+C. `rm -f` doesn't complain if there's nothing to delete.

The result is written to a temporary file next to the real one, and renamed when it's complete.
Renaming within a folder happens in one step. So `total.txt` is always a complete old version or a
complete new one, never half a file. Only you can read a file from `mktemp`: if others need the
result, add `chmod 644 "$tmp"` before the `mv`.

```run
ls
```

```output
count-pieces  orders  total.txt
```

## Leave out what you don't need

No options? Then remove `getopts`. No temporary files? Then remove `cleanup`. A template that is
longer than the work it does makes a script harder to read.

What should stay in every script: the `#!` line, `set -euo pipefail`, a check of the arguments,
messages on standard error, and quotes around the variables.

## Before you call it finished

- Is it easy to read? The [style guide](/guides/style-guide/) has the rules, and `shfmt` puts the spaces in order.
- Run it without arguments, with too many, and with a file name that contains a space.
- Run it twice. Does the second run do harm?
- Run it from another folder: `cd / && ~/count-pieces ~/orders/monday.csv`.
- Check it with [ShellCheck](/guides/test-your-scripts/).
