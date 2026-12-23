---
title: "Command group: `{ …; }`"
description: "Braces make one unit of several commands: for one redirection, one pipe, or everything after && or ||."
category: Basics
keywords: [curly braces, curly brackets, group commands, redirect several commands, block]
related: [syntax/subshell, syntax/and-or, syntax/redirect-output, syntax/functions]
exercises: [group-the-output]
setup: |
  printf 'item,price\nlamp,24\nchair,75\ndesk,180\nbin,9\n' > stock.csv
---

## One file for all

Without braces, each command would need its own `>> report.txt`. With them, one redirection is enough:

```run
{
  echo "Stock report"
  echo "Items: $(tail -n +2 stock.csv | wc -l)"
  echo "End"
} > report.txt
cat report.txt
```

```output
Stock report
Items: 4
End
```

The file is opened once, before the first command, so a plain `>` doesn't delete the earlier lines.

## On one line

The `{` needs a space after it, and the last command a semicolon (or a new line) before the `}`:

```run
{ echo "one"; echo "two"; } | wc -l
```

```output
2
```

The reason: `{` and `}` are words like `if` and `fi`, not signs like `(`.

## After `&&` and `||`

A group makes several commands depend on one condition. This is the usual way to stop a script with a
message:

```run
cat > import.sh <<'END'
[ -f "$1" ] || { echo "no such file: $1" >&2; exit 1; }
echo "importing $1"
END
bash import.sh orders.csv
bash import.sh stock.csv
```

```output
no such file: orders.csv
importing stock.csv
```

## Share one input

The commands of a group read from the same place, one after the other. Here `read` takes the first line, and
`sort` gets what is left. So the heading stays on top:

```run
{ read -r heading; echo "$heading"; sort; } < stock.csv
```

```output
item,price
bin,9
chair,75
desk,180
lamp,24
```

## Braces or brackets?

| Question | `{ …; }` | `( … )` |
|---|---|---|
| Runs in | the current shell | a [copy of it](/syntax/subshell/) |
| Variables and `cd` | stay changed | are gone afterwards |
| `exit` | ends the script, or closes your terminal | ends the brackets |
| Spaces and last `;` | needed | not needed |

```run
{ seen=yes; }
(seen=no)
echo "$seen"
```

```output
yes
```

## Usual mistakes

- **``syntax error near unexpected token `}'``**: the space after `{` is missing.
- **The prompt changes to `>`.** The semicolon before `}` is missing, so Bash takes `}` for an argument and
  waits for the end of the group. Press Ctrl+C.
- **A group in a pipe** still runs in a copy of the shell, because every part of a pipe does. Variables set
  there are lost, braces or not.
- **Mixing it up with `{a,b}`.** Braces with a comma or two dots and without spaces are
  [brace expansion](/syntax/brace-expansion/), which writes lists.
