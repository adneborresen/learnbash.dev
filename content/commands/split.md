---
title: split
description: Cuts a file into several smaller ones, by lines, by size or into a number of parts.
category: Working with text
keywords: [split large file, divide file, cut file into parts, chunks, join parts]
usage: split [OPTION]... [FILE [PREFIX]]
options:
  - flags: ["-l", "--lines"]
    arg: NUM
    text: Put this many lines into each part.
  - flags: ["-b", "--bytes"]
    arg: SIZE
    text: "Make parts of this size, such as 10M or 500K."
  - flags: ["-C", "--line-bytes"]
    arg: SIZE
    text: Make parts of at most this size, without breaking lines.
  - flags: ["-n", "--number"]
    arg: PARTS
    text: "Make this many parts: 4 cuts anywhere, l/4 only between lines."
  - flags: ["-d", "--numeric-suffixes"]
    text: "Number the parts (00, 01, 02) instead of using letters (aa, ab, ac)."
  - flags: ["-a", "--suffix-length"]
    arg: NUM
    text: Use this many letters or digits at the end of the names.
  - flags: ["--additional-suffix"]
    arg: TEXT
    text: Add this to the end of each name, such as .csv.
  - flags: ["--verbose"]
    text: Show the name of each part when it is created.
  - flags: ["--filter"]
    arg: COMMAND
    text: Send each part to this command instead of into a file; $FILE is the name it would have had.
related: [commands/cat, commands/head, commands/gzip, commands/sha256sum]
exercises: []
setup: |
  cat > orders.csv <<'XSETUPX'
  order,customer
  1002,Baker
  1005,Baker
  1007,Olsen
  1011,Adams
  1012,Li
  XSETUPX
  awk 'BEGIN { for (i = 1; i <= 9000; i++) print "log line", i }' > app.log
---

## By number of lines

Give the file, then how the names of the parts should begin:

```run
split -l 4000 app.log part-
wc -l part-*
```

```output
  4000 part-aa
  4000 part-ab
  1000 part-ac
  9000 total
```

The original stays. Without a beginning, the parts are called `xaa`, `xab` and so on. `-d` uses numbers,
and `--additional-suffix` adds an ending:

```run
split -d -l 4000 --additional-suffix=.log app.log app-
ls app-*
```

```output
app-00.log  app-01.log  app-02.log
```

## By size

`-b` is for files that aren't text, for example to get a large archive onto small disks or through an
upload limit:

```sh
split -b 100M backup.tar.gz backup.tar.gz.part-
```

It cuts at exactly this size, also in the middle of a line. For text use `-C 100M`, which only cuts
between lines.

## Into a number of parts

`-n l/3` makes three parts of about the same size and leaves the lines whole. `-n 3` would cut anywhere.

```run
split -n l/3 -d app.log third-
ls third-*
```

```output
third-00  third-01  third-02
```

## Put it back together

`cat` does it. The shell sorts the names, so the parts are in the right order:

```run
cat part-* > whole.log
cmp whole.log app.log && echo "nothing is missing"
```

```output
nothing is missing
```

If the parts travel to another machine, send a checksum along: `sha256sum backup.tar.gz` before and
after must give the same.

## CSV files: a heading in every part

Split everything except the heading (`-` stands for the input from the pipe), then put it in front of
each part:

```run
tail -n +2 orders.csv | split -l 3 - rows-
for f in rows-*; do
  { head -n 1 orders.csv; cat "$f"; } > "orders-$f.csv"
  rm "$f"
done
cat orders-rows-ab.csv
```

```output
order,customer
1011,Adams
1012,Li
```

## Usual mistakes

- **`output file suffixes exhausted`**: `-a` allows too few letters for all the parts. Leave it out, and the
  names get longer by themselves. A Mac doesn't do that: there, give more letters with `-a 3`.
- **Parts of an earlier run are still there.** `split` overwrites parts with the same name, but doesn't
  delete others, and `cat part-*` then joins too many. Use an empty folder.
- **Splitting a `.gz` file and opening one part.** The parts only make sense together. To get parts that
  work alone, unpack first: `zcat app.log.gz | split -l 100000 - part-`.
