---
title: How do I store a command in a variable?
description: Keep a command with its options in an array and run it, instead of a text variable that breaks as soon as a name contains a space.
category: Inside a script
keywords: [command as variable, run command from variable, build command, quotes in variable not working, bash array command, dynamic options, eval, dry run]
related: [syntax/arrays, guides/quoting, commands/eval, syntax/functions, syntax/word-splitting]
exercises: [a-list, grow-the-list]
setup: |
  printf 'lamp\ndesk\nchair\n' > 'May orders.txt'
  touch report.txt photo.jpg
---

Use an array, one element for each word of the command:

```run
cmd=(wc -l "May orders.txt")
"${cmd[@]}"
```

```output
3 May orders.txt
```

`"${cmd[@]}"` puts in all elements, each one as a word of its own, just as they were written in the brackets.
The spaces in the file name do no harm.

## Why not a normal variable?

Because Bash looks at quotes before it puts in variables. Quotes that come out of a variable are characters like
any other:

```run
cmd='wc -l "May orders.txt"'
$cmd
"$cmd"
```

```output
wc: '"May': No such file or directory
wc: 'orders.txt"': No such file or directory
0 total
-bash: wc -l "May orders.txt": command not found
```

Without quotes around `$cmd`, Bash splits at every space. With them, the whole text is taken for the name of one
command.

## Add options when they're needed

```run
cat > list.sh <<'END'
#!/bin/bash
set -euo pipefail
cmd=(find . -name '*.txt')
if [[ ${1:-} == --new ]]; then cmd+=(-mtime -7); fi
echo "running: ${cmd[*]@Q}"
"${cmd[@]}" | sort
END
bash list.sh --new
```

```output
running: 'find' '.' '-name' '*.txt' '-mtime' '-7'
./May orders.txt
./report.txt
```

`+=` adds words at the end. `${cmd[*]@Q}` shows the command with quotes, so that you could copy it into a
terminal. That needs Bash 4.4 or later; `printf '%q ' "${cmd[@]}"` works in older ones too.

## Only show what would be done

A function takes the command as its arguments, and either prints or runs it:

```run
cat > tidy.sh <<'END'
#!/bin/bash
set -euo pipefail
dry_run=
if [[ ${1:-} == --dry-run ]]; then dry_run=yes; fi
run() {
  if [[ $dry_run ]]; then echo "would run: ${*@Q}"; else "$@"; fi
}
run mkdir -p "old orders"
run mv "May orders.txt" "old orders/"
END
bash tidy.sh --dry-run
bash tidy.sh
ls "old orders"
```

```output
would run: 'mkdir' '-p' 'old orders'
would run: 'mv' 'May orders.txt' 'old orders/'
'May orders.txt'
```

## With a pipe or a redirection

`|`, `>` and `&&` don't work from an array: they'd be handed to the command as arguments. For more than one
command, write [a function](/syntax/functions/). It's a name for a piece of script, which is often what was
wanted in the first place:

```sh
count_orders() { sort -u "$1" | wc -l; }
count_orders "May orders.txt"
```

## Usual mistakes

- **`eval "$cmd"`** makes the text variable work, and runs everything that's in it. A file called
  `$(rm -rf ~).txt` is then a command. The array has no such risk.
- **You want the result, not the command.** Then it's `today=$(date +%F)`: that runs `date` once, now, and keeps
  what it prints.
- **`$cmd` or `"${cmd[*]}"`** with an array: the first is only the first word, the second one long word. It has
  to be `"${cmd[@]}"`.
- **`unbound variable` with an empty array.** With `set -u`, Bash before 4.4 complains about `"${options[@]}"`
  when there's nothing in it. Put the command into the same array, so that it's never empty.
