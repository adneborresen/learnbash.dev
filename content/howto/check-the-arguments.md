---
title: How do I check the arguments of my script?
description: Test how many arguments a Bash script got, whether a file exists or a number is one, and print a usage message if not.
category: Inside a script
keywords: [check number of arguments, argument missing, usage message, "$#", no arguments supplied, validate arguments, required parameter, exit 2, check if argument is a file, argument was given]
related: [syntax/positional-parameters, guides/command-line-options, syntax/file-tests, howto/is-it-a-number, syntax/default-values]
exercises: [how-do-i-use-this, say-when-it-fails, every-argument, args-parser]
setup: |
  printf 'Ada Holm\nBen Rossi\n' > names.txt
  printf 'Cleo Park\n' > more.txt
---

```sh
if (( $# != 1 )); then
  echo "Usage: ${0##*/} FILE" >&2
  exit 2
fi
```

`$#` is the number of arguments. If it isn't the right one, the script says how it's called and stops, before it has done
anything. `${0##*/}` is the script's own name without the folder. `>&2` sends the message to the error output, so that it
never ends up in a result, and 2 is the usual exit status for "called wrongly".

"At least one" is `(( $# < 1 ))`, "one or two" is `(( $# < 1 || $# > 2 ))`.

## Is it a file? Is it a number?

After the count, look at the values. `die` keeps that short:

```run
cat > labels.sh <<'END'
#!/bin/bash
die() { echo "${0##*/}: $*" >&2; exit 2; }

(( $# == 2 )) || die "usage: ${0##*/} FILE COPIES"
file=$1
copies=$2
[[ -f $file && -r $file ]] || die "can't read the file '$file'"
[[ $copies =~ ^[0-9]+$ ]] || die "COPIES must be a number, not '$copies'"

echo "$copies copies of $(wc -l < "$file") labels"
END
bash labels.sh names.txt
bash labels.sh name.txt 3
bash labels.sh names.txt three
bash labels.sh names.txt 3
```

```output
labels.sh: usage: labels.sh FILE COPIES
labels.sh: can't read the file 'name.txt'
labels.sh: COPIES must be a number, not 'three'
3 copies of 2 labels
```

Put the wrong value into the message, in quotes. That makes a typing mistake or an empty text visible. For negative and
decimal numbers, see [how to test for a number](/howto/is-it-a-number/).

| The argument should be | Test |
|---|---|
| a file you can read | `[[ -f $1 && -r $1 ]]` |
| a folder | `[[ -d $1 ]]` |
| not empty | `[[ -n $1 ]]` |
| a whole number | `[[ $1 =~ ^[0-9]+$ ]]` |
| one of a few words | `[[ $1 == start \|\| $1 == stop ]]` |
| a date such as `2026-03-01` | `[[ $1 == ????-??-?? ]] && date -d "$1" > /dev/null 2>&1` |

## The shortest way

`${1:?message}` ends the script when the argument is missing or empty. That's enough for a script only you use:

```run
cat > archive.sh <<'END'
#!/bin/bash
folder=${1:?which folder?}
echo "archiving $folder"
END
bash archive.sh; echo "exit status: $?"
```

```output
archive.sh: line 2: 1: which folder?
exit status: 1
```

If there's a sensible value for a missing argument, don't stop at all: `folder=${1:-.}` takes the folder you're in.

## Any number of files

Check all of them before you begin with the first. Otherwise a spelling mistake in the last one stops the script when half
of the work is done:

```run
cat > join.sh <<'END'
#!/bin/bash
(( $# > 0 )) || { echo "Usage: ${0##*/} FILE..." >&2; exit 2; }
for file in "$@"; do
  [[ -f $file && -r $file ]] || { echo "${0##*/}: can't read '$file'" >&2; exit 2; }
done
cat -- "$@"
END
bash join.sh names.txt moer.txt
bash join.sh names.txt more.txt
```

```output
join.sh: can't read 'moer.txt'
Ada Holm
Ben Rossi
Cleo Park
```

For options such as `-v` or `--help`, see the guide to [command-line options](/guides/command-line-options/).

## Usual mistakes

- **`[ $# < 1 ]`** compares nothing: `<` reads from a file called `1`, and the message is `1: No such file or directory`.
  Write `[ $# -lt 1 ]` or `(( $# < 1 ))`.
- **`[ $1 == "" ]`** fails with `unary operator expected` when the argument is missing. Use `[[ -z ${1:-} ]]`.
- **`$1: unbound variable`**: with `set -u`, `$1` is an error when it's missing. Check `$#` first.
- **One name becomes two arguments.** `labels.sh old names.txt 3` has three. The person who calls has to write
  `"old names.txt"`.
