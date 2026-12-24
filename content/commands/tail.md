---
title: tail
description: Prints the last lines of a file, and with -f new lines as they are added.
category: Reading files
keywords: [last lines, end of file, follow log, watch log file, live log, skip header, skip first line, follow log file, tail -f, last line, last line of a file]
usage: tail [OPTION]... [FILE]...
options:
  - flags: ["-n", "--lines"]
    arg: NUM
    text: Print the last NUM lines instead of 10. With a plus, such as +2, print everything from line 2 on.
  - flags: ["-f", "--follow"]
    text: Keep the file open and print new lines as they are added, until you press Ctrl+C.
  - flags: ["-F"]
    text: Follow like -f, and open the file again when it is replaced, as happens when logs are rotated.
  - flags: ["-c", "--bytes"]
    arg: NUM
    text: Print the last NUM bytes instead of lines.
  - flags: ["-q", "--quiet", "--silent"]
    text: Don't print the file names when several files are given.
  - flags: ["-v", "--verbose"]
    text: Always print the file name above the lines.
  - flags: ["-s", "--sleep-interval"]
    arg: SECONDS
    text: With -f, look for new lines this often; the default is once a second.
  - flags: ["--pid"]
    arg: PID
    text: With -f, stop when the process with this number ends.
  - flags: ["--retry"]
    text: With -f, keep trying to open a file that doesn't exist yet.
related: [commands/head, commands/less, commands/grep, guides/read-logs]
exercises: [first-and-last-lines, skip-the-header, follow-the-log, lines-in-total]
setup: |
  cat > app.log <<'EOF'
  08:01 INFO  shop started
  08:14 ERROR payment: card refused
  08:15 INFO  payment retried
  08:40 WARN  stock low: desk lamp
  09:02 ERROR search: timeout
  09:03 INFO  search restarted
  EOF
  printf 'name,city\nAda,London\nGrace,New York\n' > customers.csv
---

## The last lines of a file

Without options you get ten lines. `-n` sets another number:

```run
tail -n 2 app.log
```

```output
09:02 ERROR search: timeout
09:03 INFO  search restarted
```

New entries are added at the end of a log, so this is the quickest look at what just happened.
`tail -2 app.log` means the same.

## Follow a log live

`-f` prints the last lines, then waits and prints every new line as it is written. Press Ctrl+C to stop.

```sh
tail -f app.log
```

Many systems rename a log every night and start a new file. `tail -f` stays with the renamed file, and
nothing new appears. `-F` switches to the new file:

```sh
tail -F /var/log/shop/app.log
```

To see only the lines you're interested in, add `grep`:

```sh
tail -F app.log | grep ERROR
```

If more commands follow `grep`, use `grep --line-buffered`. Otherwise it collects many lines before it
passes them on.

## Skip the header

With a plus, `-n` means "from this line on". `+2` leaves out the first line:

```run
tail -n +2 customers.csv
```

```output
Ada,London
Grace,New York
```

The number is the first line that is printed, not how many are skipped.

## The last matches

```run
grep ERROR app.log | tail -n 1
```

```output
09:02 ERROR search: timeout
```

## Usual mistakes

- **`tail -f` shows nothing.** It's waiting: no new lines are being written. Ctrl+C ends it.
- **`tail +2 file`** is an old way of writing `tail -n +2 file` that not every version accepts. Write the `-n`.
- **`tail -n 2` instead of `tail -n +2`.** Without the plus, you get the last two lines.
- **Everything arrives at once, not live.** The program that writes the log holds lines back. That is the
  program's setting, not a problem with `tail`.
