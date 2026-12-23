---
title: getopts
description: Reads the one-letter options of a script, such as -v or -o FILE, one after the other.
category: Shell built-ins
keywords: [parse options, script arguments, command line flags, command line options, getopt]
usage: getopts OPTSTRING NAME
options: []
related: [syntax/getopts, commands/shift, guides/command-line-options, syntax/case, syntax/positional-parameters]
exercises: [options-like-the-pros, how-do-i-use-this]
setup: |
  cat > export.sh <<'EOF'
  #!/bin/bash
  verbose=no
  output=orders.csv
  while getopts 'vo:' option; do
    case $option in
      v) verbose=yes ;;
      o) output=$OPTARG ;;
      *) echo "Usage: $0 [-v] [-o FILE] MONTH" >&2; exit 2 ;;
    esac
  done
  shift $((OPTIND - 1))
  echo "verbose: $verbose, output: $output, month: $1"
  EOF
  chmod +x export.sh
---

## A script with options

```run
cat export.sh
```

```output
#!/bin/bash
verbose=no
output=orders.csv
while getopts 'vo:' option; do
  case $option in
    v) verbose=yes ;;
    o) output=$OPTARG ;;
    *) echo "Usage: $0 [-v] [-o FILE] MONTH" >&2; exit 2 ;;
  esac
done
shift $((OPTIND - 1))
echo "verbose: $verbose, output: $output, month: $1"
```

All the ways people write options work, without further effort:

```run
./export.sh may
./export.sh -v -o may.csv may
./export.sh -vomay.csv may
```

```output
verbose: no, output: orders.csv, month: may
verbose: yes, output: may.csv, month: may
verbose: yes, output: may.csv, month: may
```

## How it works

- `'vo:'` lists the letters the script knows. A colon after a letter means that it takes a value.
- Each call of `getopts` puts the next letter into `option`, and its value into `OPTARG`. When there are no more options,
  it fails, which ends the loop.
- `OPTIND` is the position of the next argument. `shift $((OPTIND - 1))` removes the options, so that `$1` is the first real
  argument.

| Written | Meaning |
|---|---|
| `v` | `-v` is a switch |
| `o:` | `-o` needs a value |
| `:` at the very start | print no error messages; the script handles them |

## Wrong options

For an unknown letter or a missing value, `getopts` prints a message and puts `?` into the variable. The `*)` line catches
that:

```run
./export.sh -x may
./export.sh -o
```

```output
./export.sh: illegal option -- x
Usage: ./export.sh [-v] [-o FILE] MONTH
./export.sh: option requires an argument -- o
Usage: ./export.sh [-v] [-o FILE] MONTH
```

To write your own messages, start the list with a colon. `OPTARG` then holds the letter:

```sh
while getopts ':vo:' option; do
  case $option in
    v)  verbose=yes ;;
    o)  output=$OPTARG ;;
    :)  echo "-$OPTARG needs a value" >&2; exit 2 ;;
    \?) echo "unknown option -$OPTARG" >&2; exit 2 ;;
  esac
done
```

## What it can't do

- **Long options** such as `--output`. Write a loop with `case` and [`shift`](/commands/shift/) for those.
- **Options after the other arguments.** It stops at the first word that isn't an option:

```run
./export.sh may -v
```

```output
verbose: no, output: orders.csv, month: may
```

## Usual mistakes

- **The colon on the wrong side.** `o:` gives `-o` a value; `:o` only switches the messages off.
- **`shift` forgotten.** `$1` is then still `-v`.
- **Used in a function a second time, it finds nothing.** `OPTIND` still stands at the end. Write `local OPTIND=1` at the start of
  the function.
- **`getopt`** without the s is a separate program, different on each system. In Bash scripts, use `getopts`.
