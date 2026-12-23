---
title: "Read lines: `while IFS= read -r line`"
description: Go through a file or a command's output line by line in Bash, without losing spaces or backslashes.
category: Loops and functions
keywords: [read file line by line, loop over lines, for each line in file, process a text file, read csv, last line missing]
related: [commands/read, syntax/while-loop, commands/mapfile, syntax/process-substitution, guides/read-csv-and-json]
exercises: [line-by-line, split-the-record, a-careful-loop, merge-configs, users-report]
setup: |
  printf 'desk\n  desk, small\nlamp C:\\new' > names.txt
  printf 'desk;140;2\nlamp;25;40\n' > stock.csv
  printf '# our servers\nweb01\n\ndb01\n' > servers.txt
---

## A complete example

```run
while IFS= read -r line; do
  echo "[$line]"
done < servers.txt
```

```output
[# our servers]
[web01]
[]
[db01]
```

The file stands at the end, after `done <`. Each round, `read` puts the next line into `line`. At the end of the
file it fails, and the loop stops. The square brackets only make the start and the end of each line visible.

- `IFS=` keeps spaces at the start and end of a line.
- `-r` keeps backslashes.

Without them, the lines change on the way:

```run
while read line; do echo "[$line]"; done < names.txt
```

```output
[desk]
[desk, small]
```

And a third line is missing.

## When the last line has no line break

`read` then fills the variable, but reports the end of the file, so the loop stops too early. This version also
handles the rest:

```run
while IFS= read -r line || [[ -n $line ]]; do
  echo "[$line]"
done < names.txt
```

```output
[desk]
[  desk, small]
[lamp C:\new]
```

Files from other people, or from Windows, often end like this.

## Split each line into fields

Put the separator into `IFS`, and give one name for each field:

```run
while IFS=';' read -r product price stock; do
  echo "$product: $stock pieces at $price"
done < stock.csv
```

```output
desk: 2 pieces at 140
lamp: 40 pieces at 25
```

If a line has more fields than there are names, the last name gets the rest of the line. This is enough for simple
files. It doesn't understand CSV with quotes, such as `"desk; large";140`.

## Skip lines

```run
while IFS= read -r server; do
  [[ -z $server || $server == \#* ]] && continue
  echo "checking $server"
done < servers.txt
```

```output
checking web01
checking db01
```

## The output of a command

Write `< <(command)`, with a space between the two `<`. Variables you set in the loop are still there afterwards:

```run
total=0
while IFS=';' read -r product price stock; do
  total=$(( total + price * stock ))
done < <(grep -v '^#' stock.csv)
echo "$total"
```

```output
1280
```

With `grep … | while …; do …; done` the loop runs in a copy of the shell, and `total` would be 0 at the end.

## All lines into an array

If you need the lines more than once, read them all at once:

```run
mapfile -t names < servers.txt
echo "${#names[@]} lines, the second is ${names[1]}"
```

```output
4 lines, the second is web01
```

## Often you don't need a loop

`grep`, `sed`, `sort` and `awk` go through all lines by themselves, and much faster. The total above is
`awk -F';' '{ sum += $2 * $3 } END { print sum }' stock.csv`.

## Usual mistakes

- **`for line in $(cat file)`** gives words, not lines.
- **The loop stops after the first line.** A command inside, often `ssh` or `ffmpeg`, reads the rest of the file
  as its own input. Give it another one: `ssh "$server" uptime < /dev/null`. `ffmpeg` has
  [an option for it](/howto/convert-audio-and-video/#a-whole-folder).
- **`< file` after `while`** instead of after `done`: `while read -r line < file` opens the file again in each
  round, and gets the first line for ever.
- **`cat file | while read …`** loses the variables that are set in the loop. Use `done < file`.
- **Empty fields between tabs disappear.** With `IFS=$'\t'`, two tabs in a row count as one. With `;` or `,`, an
  empty field stays empty.
- **Lines that end in `\r`** come from Windows and look strange when printed. Remove it: `line=${line%$'\r'}`.
