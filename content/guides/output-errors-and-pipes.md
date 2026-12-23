---
title: Output, errors and pipes
description: "Where a command's text comes from and where it goes: input, output, error messages, files and pipes, from the beginning."
category: Understand the shell
keywords: [stdin stdout stderr, redirection, standard output, standard error, 2>&1, save output to file, file descriptor, log everything, stdout vs stderr]
related: [syntax/pipe, syntax/redirect-output, syntax/redirect-errors, commands/tee, syntax/dev-null]
exercises: [save-the-evidence, two-kinds-of-output, everything-in-one-log, filter-the-errors, quiet-night-job]
setup: |
  mkdir -p logs
  printf '09:01 GET /lamp 200\n09:02 GET /tray 404\n09:04 GET /lamp 200\n' > logs/monday.log
  printf '10:11 GET /lamp 200\n10:15 GET /desk 404\n' > logs/tuesday.log
---

Every command starts with three connections. They have numbers:

| Number | Name | For | Normally connected to |
|---|---|---|---|
| 0 | Standard input, stdin | What the command reads | The keyboard |
| 1 | Standard output, stdout | Its result | The screen |
| 2 | Standard error, stderr | Its error messages | The screen |

The command doesn't have to know what's at the other end. You can connect each one to something
else: a file, or another command. Nearly all the signs in this guide do just that.

## Save the output

`>` connects standard output to a file. Nothing appears on the screen any more:

```run
grep 404 logs/monday.log > missing.txt
cat missing.txt
```

```output
09:02 GET /tray 404
```

If the file exists, `>` empties it first. `>>` adds to the end:

```run
grep 404 logs/tuesday.log >> missing.txt
cat missing.txt
```

```output
09:02 GET /tray 404
10:15 GET /desk 404
```

Bash does the emptying before the command starts. That's why `sort list > list` leaves you with an
empty file.

## Two kinds of output

Now one of the files has a wrong name:

```run
grep -h 404 logs/monday.log logs/sunday.log > missing.txt
cat missing.txt
```

```output
grep: logs/sunday.log: No such file or directory
09:02 GET /tray 404
```

The message came to the screen, although the output went to a file. It's meant to be like that: the
results stay clean, and you still hear about problems. To redirect messages, name their number:

```run
grep -h 404 logs/monday.log logs/sunday.log > missing.txt 2> problems.txt
cat problems.txt
```

```output
grep: logs/sunday.log: No such file or directory
```

If you don't want to see them at all, send them to [`/dev/null`](/syntax/dev-null/), the file that
keeps nothing:

```run
grep -h 404 logs/*.log logs/sunday.log 2> /dev/null
```

```output
09:02 GET /tray 404
10:15 GET /desk 404
```

Do that only with messages you expect. The one you didn't expect goes the same way.

## Both into one file

`2>&1` means: connect 2 to wherever 1 goes now. For a log you want both:

```run
ls logs/monday.log logs/sunday.log > all.txt 2>&1
cat all.txt
```

```output
ls: cannot access 'logs/sunday.log': No such file or directory
logs/monday.log
```

The order of the two matters, because Bash reads them from left to right. In the wrong order, 2 is
connected to where 1 goes at that moment, the screen, and only then 1 is moved to the file:

```run
ls logs/monday.log logs/sunday.log 2>&1 > all.txt
cat all.txt
```

```output
ls: cannot access 'logs/sunday.log': No such file or directory
logs/monday.log
```

The message was on the screen this time, and not in the file. `&> all.txt` is Bash's short way for
`> all.txt 2>&1`. It leaves no order to get wrong.

In the file, a message can stand before a result that was produced earlier. Many programs save up
their output when it goes to a file, but write messages at once.

## From one command to the next

A pipe `|` connects the standard output of one command to the standard input of the next. Small
tools become a large one:

```run
cat logs/*.log | cut -d' ' -f3 | sort | uniq -c | sort -rn
```

```output
      3 /lamp
      1 /tray
      1 /desk
```

Build a line like this step by step. Run the first part, look at the output, add the next part.

Error messages don't go through the pipe. They still appear on the screen, past all the other
commands:

```run
cat logs/sunday.log | wc -l
```

```output
cat: logs/sunday.log: No such file or directory
0
```

To search the messages as well, join them before the pipe: `command 2>&1 | grep -i warning`.

## See it and keep it

[`tee`](/commands/tee/) writes its input to a file and also passes it on:

```run
grep -h 404 logs/*.log | tee missing.txt | wc -l
cat missing.txt
```

```output
2
09:02 GET /tray 404
10:15 GET /desk 404
```

`tee -a` adds to the file. Together with `sudo` it also writes to files that need administrator
rights: `echo "127.0.0.1 shop.test" | sudo tee -a /etc/hosts`.

## Input from a file or from the script

`<` connects standard input to a file. Most commands accept a file name anyway, but some only read
their input:

```run
tr '/' ':' < missing.txt
wc -l < missing.txt
```

```output
09:02 GET :tray 404
10:15 GET :desk 404
2
```

`wc` was given no name here, so it prints only the number. That's useful in scripts.

Text can also come from the line itself, or from the lines below it:

```run
wc -w <<< "three short words"
cat <<'END'
Dear colleague,
the backup is done.
END
```

```output
3
Dear colleague,
the backup is done.
```

These are the [here-string](/syntax/here-string/) and the [here-document](/syntax/here-document/).

`diff` wants two files. `<( … )` makes a command's output look like one:

```run
diff <(cut -d' ' -f3 logs/monday.log) <(cut -d' ' -f3 logs/tuesday.log)
```

```output
2,3c2
< /tray
< /lamp
---
> /desk
```

## Your own scripts

Send your error messages to standard error too. Then the results of your script can be saved and
piped, like those of any other command:

```run
cat > count.sh <<'END'
#!/bin/bash
if [ ! -f "$1" ]; then
  echo "count.sh: no such log: $1" >&2
  exit 1
fi
wc -l < "$1"
END
bash count.sh logs/sunday.log > result.txt
bash count.sh logs/monday.log > result.txt
cat result.txt
```

```output
count.sh: no such log: logs/sunday.log
3
```

To send everything a script prints to a log, put this line near its beginning:

```sh
exec >> /var/log/backup.log 2>&1
```

## In short

| You want | Write |
|---|---|
| Only the result in a file | `cmd > file` |
| Only the messages in a file | `cmd 2> file` |
| Both in one file | `cmd > file 2>&1` |
| Both in one file, added to the end | `cmd >> file 2>&1` |
| No messages | `cmd 2> /dev/null` |
| Nothing at all | `cmd > /dev/null 2>&1` |
| Both through a pipe | `cmd 2>&1 \| less` |
| On the screen and in a file | `cmd 2>&1 \| tee file` |
