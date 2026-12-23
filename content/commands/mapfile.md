---
title: mapfile
description: Reads the lines of a file or a command's output into an array, one element per line.
category: Shell built-ins
keywords: [readarray, file into array, lines into array, read all lines, command output to array]
usage: mapfile [-t] [OPTION]... [ARRAY]
options:
  - flags: ["-t"]
    text: Leave out the line break at the end of each line.
  - flags: ["-n"]
    arg: NUM
    text: Read at most NUM lines.
  - flags: ["-s"]
    arg: NUM
    text: Skip the first NUM lines.
  - flags: ["-d"]
    arg: CHAR
    text: Split at this character instead of at line breaks. An empty text ('') means the null byte.
  - flags: ["-O"]
    arg: NUM
    text: Fill the array from this position on, and keep what is already in it.
  - flags: ["-u"]
    arg: FD
    text: Read from this file descriptor instead of the normal input.
related: [syntax/arrays, commands/read, syntax/read-lines, syntax/process-substitution, syntax/for-loop]
exercises: [lines-into-a-list]
setup: |
  # Bash's <( ) hands out names in /dev/fd. Linux systems normally have it.
  [ -e /dev/fd ] || ln -s /proc/self/fd /dev/fd
  printf 'article,stock\ndesk lamp,12\noffice chair,0\nbookshelf,7\n' > stock.csv
  mkdir orders
  touch orders/{monday,tuesday}.txt 'orders/next week.txt'
---

## A file into an array

```run
mapfile -t lines < stock.csv
echo "${#lines[@]} lines, the second is: ${lines[1]}"
```

```output
4 lines, the second is: desk lamp,12
```

Counting starts at 0, so `${lines[1]}` is the second line. Always write `-t`; without it every element ends
with a line break. `readarray` is the same command under another name.

## A command's output into an array

```run
mapfile -t files < <(find orders -name '*.txt' | sort)
printf '[%s]\n' "${files[@]}"
```

```output
[orders/monday.txt]
[orders/next week.txt]
[orders/tuesday.txt]
```

`< <(…)` lets `mapfile` read the output as if it were a file. There's a space between the two `<`.

The name with a space stays in one piece. The often seen `files=($(find …))` splits at every space and would
make four elements of these three.

## Only some of the lines

`-s` skips lines at the start, such as a header. `-n` limits how many are read:

```run
mapfile -t -s 1 -n 2 rows < stock.csv
declare -p rows
```

```output
declare -a rows=([0]="desk lamp,12" [1]="office chair,0")
```

## Go through the lines

```run
mapfile -t -s 1 rows < stock.csv
for row in "${rows[@]}"; do
  echo "${row%,*}: ${row#*,} left"
done
```

```output
desk lamp: 12 left
office chair: 0 left
bookshelf: 7 left
```

An array is worth it when you need the lines more than once, their number, or the last one (`${rows[-1]}`). To
go through a file once, a `while read` loop needs less memory, because `mapfile` keeps everything.

## File names from `find`

A file name can contain a line break. To be safe from that too, separate the names with null bytes:

```run
mapfile -t -d '' files < <(find orders -name '*.txt' -print0)
echo "${#files[@]} files"
```

```output
3 files
```

## Usual mistakes

- **`command | mapfile -t lines` leaves the array empty.** The right side of a pipe runs in its own copy of
  the shell. Use `mapfile -t lines < <(command)`.
- **It adds nothing to an existing array**: the old content is deleted first.
  `mapfile -t -O "${#lines[@]}" lines` appends.
- **`mapfile: command not found`**: Bash 4 or newer is needed, and 4.4 for `-d`. The one on a Mac is 3.2;
  there, use a `while read` loop.
- **`${lines}`** is only the first element. All of them are `"${lines[@]}"`.
