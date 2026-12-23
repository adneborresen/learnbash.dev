---
title: When a script grows
description: "Keep a Bash script readable while it grows: functions, settings from outside, a second file with source, tests, and when to change to Python."
category: Write better scripts
keywords: [structure bash script, organise large bash script, split bash script into files, bash library, bash modules, main function, readonly constants, configuration, sourcing, refactor shell script]
related: [guides/script-template, guides/test-your-scripts, syntax/functions, syntax/local-variables, commands/source, guides/bash-or-python, guides/style-guide]
exercises: [function-inputs, function-answers, a-sensible-default, prove-it]
setup: |
  mkdir -p reorder
  printf '%s\n' item,pieces,minimum 'desk lamp,2,5' bookend,14,10 tray,0,8 'pen pot,6,6' > reorder/stock.csv
---

A script of twenty lines is read from top to bottom, and needs no plan. At a hundred lines, you look for the place
that does a certain thing, and a change at one end breaks something at the other. This guide takes one small
script and lets it grow in four steps. Each step solves a problem that the one before has.

The [template](/guides/script-template/) has the parts around the work: help text, options, clean-up. Here it's
about the work itself.

## The first version

The warehouse has a list with the pieces of each item and the least there should be. What is below that is ordered,
up to twice the minimum, in boxes of 10.

```run
cd reorder
cat stock.csv
cat > reorder <<'END'
#!/usr/bin/env bash
set -euo pipefail
while IFS=, read -r item pieces minimum; do
  if (( pieces < minimum )); then
    missing=$(( minimum * 2 - pieces ))
    echo "$item,$(( (missing + 9) / 10 ))"
  fi
done < <(tail -n +2 stock.csv)
END
chmod +x reorder
./reorder
```

```output
item,pieces,minimum
desk lamp,2,5
bookend,14,10
tray,0,8
pen pot,6,6
desk lamp,1
tray,2
```

For a week, that's a good script. Then somebody wants boxes of 12, somebody else has a second list, and the first
order is wrong because nobody could tell what `+ 9` was for.

## 1. Functions: give each thought a name

A function is a piece of the script with a name. Two kinds are worth having:

- It **answers yes or no** with its exit status, and is used after `if`.
- It **prints a result**, and is used in `$( )` or in a pipe.

```run
cat > reorder <<'END'
#!/usr/bin/env bash
# reorder: lists what the warehouse has to order, as "item,boxes"
set -euo pipefail

# is_count TEXT: succeeds if TEXT is a whole number, without a 0 in front
is_count() {
  [[ $1 =~ ^(0|[1-9][0-9]{0,8})$ ]]
}

# is_low PIECES MINIMUM: succeeds if there are too few
is_low() {
  local pieces=$1 minimum=$2
  (( pieces < minimum ))
}

# boxes_for PIECES SIZE: prints how many boxes hold them, rounded up
boxes_for() {
  local pieces=$1 size=$2
  echo $(( (pieces + size - 1) / size ))
}

# order_list FILE SIZE: prints a line for each item that is low
order_list() {
  local file=$1 size=$2 item pieces minimum missing
  while IFS=, read -r item pieces minimum; do
    if ! is_count "$pieces" || ! is_count "$minimum"; then
      echo "$file: wrong number for $item" >&2
      return 1
    fi
    if is_low "$pieces" "$minimum"; then
      missing=$(( minimum * 2 - pieces ))
      echo "$item,$(boxes_for "$missing" "$size")"
    fi
  done < <(tail -n +2 "$file")
}

main() {
  order_list stock.csv 10
}

main "$@"
END
./reorder
```

```output
desk lamp,1
tray,2
```

It's longer, and easier to read: `main` says what happens, and you only look into `boxes_for` if you want to know
how boxes are counted. Some rules keep it that way:

- **A function gets what it needs as arguments**, and doesn't reach for variables of the script. Then you can
  understand it, move it and test it on its own.
- **`local` for every variable.** Without it, the `item` of one function overwrites the `item` of another. See
  [local variables](/syntax/local-variables/).
- **One line of comment**: the arguments, and what comes back. `$1` alone tells nobody anything.
- **Messages for people go to the error output.** Whatever a function prints otherwise is part of its result.

If you can't find a name for a function, or the name has an "and" in it, it does two things.

`is_count` closes a hole. With a line such as `shelf,08,10` in the list, the first version printed an error message and
went on without the shelf: Bash can't [calculate with `08`](/errors/value-too-great-for-base/), and a calculation that
fails is a "no" for `if`. Now `order_list` returns 1, and `set -e` ends the script.

## 2. Settings at the top, changeable from outside

`stock.csv` and `10` are still hidden in the middle. Settings belong at the top, with a value that is right most of
the time. `${NAME:-value}` takes it from the environment if it's set there:

```sh
stock_file=${REORDER_STOCK:-stock.csv}
box_size=${REORDER_BOX_SIZE:-10}
```

Now nobody has to change the script for another list:

```sh
REORDER_BOX_SIZE=12 ./reorder
```

- Begin the names with the name of your tool. `BOX_SIZE` could belong to anybody, and a name such as `PATH` or
  `HOME` is already in use.
- `readonly` protects a value that must never change while the script runs. Bash then refuses every other
  assignment. Use it for constants, and write `readonly x` on a line of its own after `x=$(command)`: together, a
  failure of the command would go unnoticed.
- Check settings before you work with them, like arguments. In a calculation, Bash would take the word `ten` for the
  name of a variable, and [worse things](/guides/secure-scripts/) can happen.

What a user changes at every call is an [option](/guides/command-line-options/) instead. If there are more than about
five settings, a [settings file](/howto/read-a-settings-file/) is easier to handle.

## 3. A second file, loaded with source

When a second script needs `boxes_for` too, or the file has grown to several hundred lines, move the functions into a
file of their own. In your editor, that's cutting and pasting; here `sed` takes the lines 5 to 35 out of the version
above:

```run
mkdir -p lib
{
  echo '# shellcheck shell=bash'
  echo '# Functions for stock lists. Read this file with source.'
  echo
  sed -n '5,35p' reorder
} > lib/stock.sh
grep -B 1 '^[a-z_]*()' lib/stock.sh
```

```output
# is_count TEXT: succeeds if TEXT is a whole number, without a 0 in front
is_count() {
--
# is_low PIECES MINIMUM: succeeds if there are too few
is_low() {
--
# boxes_for PIECES SIZE: prints how many boxes hold them, rounded up
boxes_for() {
--
# order_list FILE SIZE: prints a line for each item that is low
order_list() {
```

Such a file only contains functions. It changes nothing when it's read: no output, no `cd`, no `set -e`. Those are
decisions of the script. It needs neither a `#!` line nor `chmod +x`; the first comment tells ShellCheck which
language it is. `shellcheck -x reorder` will then check both files together.

The script reads that file with [`source`](/commands/source/). What is left in it are the decisions: the
settings of step 2, checks, and what the user can ask for.

```run
cat > reorder <<'END'
#!/usr/bin/env bash
# reorder: lists what the warehouse has to order, as "item,boxes"
#   reorder          the list
#   reorder boxes    only the number of boxes
# REORDER_STOCK and REORDER_BOX_SIZE change the stock list and the box size.
set -euo pipefail

here=$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)
readonly here
source "$here/lib/stock.sh"

stock_file=${REORDER_STOCK:-$here/stock.csv}
box_size=${REORDER_BOX_SIZE:-10}

die() {
  echo "reorder: $*" >&2
  exit 1
}

check_settings() {
  [[ -r $stock_file ]] || die "can't read $stock_file"
  [[ $box_size =~ ^[1-9][0-9]{0,3}$ ]] || die "not a box size: $box_size"
}

cmd_list() {
  order_list "$stock_file" "$box_size"
}

cmd_boxes() {
  local list
  list=$(order_list "$stock_file" "$box_size")
  awk -F , '{ sum += $2 } END { print sum + 0 }' <<< "$list"
}

main() {
  check_settings
  case ${1:-list} in
    list) cmd_list ;;
    boxes) cmd_boxes ;;
    *) die "unknown command: $1" ;;
  esac
}

if [[ ${BASH_SOURCE[0]} == "$0" ]]; then
  main "$@"
fi
END
cd ..
reorder/reorder
reorder/reorder boxes
REORDER_BOX_SIZE=3 reorder/reorder boxes
```

```output
desk lamp,1
tray,2
3
9
```

- **`$here`** is [the folder of the script](/howto/folder-of-the-script/). `source lib/stock.sh` alone would only
  work if you happen to be in the right folder. It was run from another one here.
- **`cmd_list` and `cmd_boxes`** are what the user can ask for, and the `case` in `main` is the table of contents.
  A new command is a new function and a new line there. They hand the settings on as arguments, so the functions in
  `lib/` don't need to know that there are any.
- **The last three lines** start `main` only if the file was run, and not if another script reads it with
  `source`. The next step needs that.

And when something is wrong, it says so before it does anything:

```run
REORDER_STOCK=old.csv reorder/reorder
REORDER_BOX_SIZE=ten reorder/reorder
reorder/reorder bxes
```

```output
reorder: can't read old.csv
reorder: not a box size: ten
reorder: unknown command: bxes
```

## 4. Tests

Now each function can be tried on its own. This is where the work of step 1 pays off: `boxes_for` needs no stock list
to be tested.

```run
cat > reorder/test.sh <<'END'
#!/usr/bin/env bash
here=$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)
source "$here/reorder"
set +e
failed=0

equal() {
  if [[ $2 == "$3" ]]; then echo "ok    $1"; return; fi
  echo "FAIL  $1: expected [$2], got [$3]"
  failed=$(( failed + 1 ))
}

equal "10 pieces fit in 1 box" 1 "$(boxes_for 10 10)"
equal "11 pieces need 2" 2 "$(boxes_for 11 10)"
is_low 6 6; equal "exactly the minimum is enough" 1 "$?"

list=$(mktemp)
trap 'rm -f -- "$list"' EXIT
printf '%s\n' item,pieces,minimum shelf,1,4 vase,9,2 > "$list"
equal "only what is low" "shelf,1" "$(order_list "$list" 10)"

echo 'lamp,08,10' >> "$list"
order_list "$list" 10 > /dev/null 2>&1; equal "refuses 08" 1 "$?"

(( failed == 0 ))
END
bash reorder/test.sh
```

```output
ok    10 pieces fit in 1 box
ok    11 pieces need 2
ok    exactly the minimum is enough
ok    only what is low
ok    refuses 08
```

`source` brought the `set -e` of the script along. `set +e` switches it off again, because a test wants to see
failures and not stop at them. More about this in [Test your scripts](/guides/test-your-scripts/).

## How it looks in the end

```run
ls -R reorder
```

```output
reorder:
lib  reorder  stock.csv  test.sh

reorder/lib:
stock.sh
```

| Where | What |
|---|---|
| `reorder` | The command: settings, checks, `main` |
| `lib/` | Functions, one file for each subject |
| `test.sh` | Tests |

To use it from anywhere, put a link into a folder of your `PATH`: `ln -s ~/reorder/reorder ~/bin/`. For that, `here`
has to follow the link to the real file, with `realpath`:

```sh
here=$(dirname "$(realpath "${BASH_SOURCE[0]}")")
```

**Don't split too early.** One file is easier to copy to a server, to send to somebody and to read. A script of 200
lines with good functions is fine as one file.

## When it's time for something else

A growing script answers a need, so growing is good. These are signs that Bash is no longer the right place for it:

- You build tables out of arrays, such as one array for the names and a second one for the prices.
- Functions have to return several values, or hand lists to each other.
- Half of the lines check whether the other half worked.
- You calculate with decimals or dates in more than one place.
- There's a CSV file with quotes, or JSON that you change and write again.
- You're afraid to change it.

For `reorder`, that would be the day when suppliers, prices and delivery times are added. Then keep the command and
its answers as they are, and replace the inside: first `lib/stock.sh`, by a small Python program that prints the
same list. [Bash or Python?](/guides/bash-or-python/) shows how the two work together. The tests from step 4 tell
you whether the new one does the same.

## Usual mistakes

- **`main` with 150 lines.** Moving everything into a function changes nothing. Look for the parts with a name.
- **Functions that change variables of the script** for others to read. At the third one, nobody knows any more who
  sets what. Print the result and catch it, or return a status.
- **`exit` in a function of `lib/`.** It ends the whole script, and closes your terminal if you've read the file there.
  Inside `$( )` it's the opposite: only that part ends, and the script may go on. Return a failure, and let the script
  decide.
- **A function named like a command**, such as `test`, `install` or `sort`. From then on, your function runs
  everywhere in the script, also where you meant the program.
- **A file `utils.sh`** for everything that has no place. Name files after what they're about: `stock.sh`,
  `mail.sh`.
