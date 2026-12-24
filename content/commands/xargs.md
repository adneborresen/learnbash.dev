---
title: xargs
description: Turns the lines or words it reads into arguments for another command.
category: Working with text
keywords: [run command for each line, use output as arguments, pipe into command, run in parallel, for each file, "unmatched single quote"]
usage: xargs [OPTION]... [COMMAND [ARGUMENT]...]
options:
  - flags: ["-0", "--null"]
    text: Read entries that end in a null byte. Together with find -print0, safe for every file name.
  - flags: ["-d", "--delimiter"]
    arg: CHAR
    text: "Split the input at this character only. With '\\n', each line is one argument, spaces included."
  - flags: ["-I"]
    arg: "{}"
    text: "Run the command once per line and put the line where {} (or the text you choose) stands."
  - flags: ["-n", "--max-args"]
    arg: NUM
    text: Give the command at most this many arguments at a time.
  - flags: ["-L", "--max-lines"]
    arg: NUM
    text: Use at most this many lines of input for each run.
  - flags: ["-P", "--max-procs"]
    arg: NUM
    text: "Run up to this many commands at the same time; 0 means as many as possible."
  - flags: ["-r", "--no-run-if-empty"]
    text: Don't run the command at all if there is no input.
  - flags: ["-t", "--verbose"]
    text: Show each command before running it.
  - flags: ["-p", "--interactive"]
    text: Ask before running each command.
  - flags: ["-a", "--arg-file"]
    arg: FILE
    text: Read from this file instead of the pipe.
  - flags: ["-o", "--open-tty"]
    text: Let the command use the keyboard, for editors and other interactive programs.
related: [commands/find, commands/grep, syntax/for-loop, syntax/pipe, guides/parallel]
exercises: [hand-over-the-names, awkward-names]
setup: |
  mkdir -p invoices
  printf 'lamp 2\n' > invoices/1007.txt
  printf 'desk 1\nchair 4\n' > invoices/1011.txt
  printf 'lamp 1\n' > 'invoices/1012 copy.txt'
  printf 'invoices/1007.txt\ninvoices/1011.txt\ninvoices/1012 copy.txt\n' > to-check.txt
  printf '%s\n' oslo leeds bergen > cities.txt
---

## Turn input into arguments

Some commands don't read text from a pipe: they want names behind the command. `xargs` reads the
names and puts them there.

Here the first two names of a list:

```run
head -n 2 to-check.txt
head -n 2 to-check.txt | xargs cat
```

```output
invoices/1007.txt
invoices/1011.txt
lamp 2
desk 1
chair 4
```

The second line runs `cat invoices/1007.txt invoices/1011.txt`. Without `xargs`, `cat` would print the
names again instead of opening the files.

## See what it would do

Put `echo` in front of the command, and you see what would run. Do this before `rm`, `mv` or `kill`:

```run
head -n 2 to-check.txt | xargs echo rm
```

```output
rm invoices/1007.txt invoices/1011.txt
```

`-t` shows each command and runs it, `-p` asks first.

## File names with spaces

`xargs` splits its input at spaces as well as at line ends, and one name becomes two:

```run
find invoices -name '*copy*' | xargs cat
```

```output
cat: invoices/1012: No such file or directory
cat: copy.txt: No such file or directory
```

Separate the names with null bytes, which can't occur in a name. `find` writes them with `-print0`,
`grep -l` with `-Z`, and `xargs -0` reads them:

```run
find invoices -name '*copy*' -print0 | xargs -0 cat
```

```output
lamp 1
```

For a list with one name per line, `-d '\n'` splits only at line ends:

```run
xargs -d '\n' wc -l < to-check.txt
```

```output
 1 invoices/1007.txt
 2 invoices/1011.txt
 1 invoices/1012 copy.txt
 4 total
```

## Put the argument somewhere else

`xargs` puts the names at the end. With `-I {}`, they go where `{}` stands, and the command runs once for
each line:

```run
xargs -I {} echo 'mkdir -p reports/{}/2026' < cities.txt
```

```output
mkdir -p reports/oslo/2026
mkdir -p reports/leeds/2026
mkdir -p reports/bergen/2026
```

Copying is a common case: `find photos -name '*.jpg' -print0 | xargs -0 -I {} cp {} backup/`. With GNU `cp`,
`xargs -0 cp -t backup/` does it with far fewer runs.

## A few at a time

Normally `xargs` uses as many arguments per run as fit. `-n` sets a limit:

```run
xargs -n 2 echo < cities.txt
```

```output
oslo leeds
bergen
```

## Several at the same time

`-P 4` runs up to four commands at once. Together with `-n 1` or `-I`, that uses all processors or makes
up for slow connections:

```sh
# Compress every log, four at a time
find logs -name '*.log' -print0 | xargs -0 -n 1 -P 4 gzip
# Download a list of addresses, eight at a time
xargs -n 1 -P 8 curl -sSO < addresses.txt
```

The commands finish in any order, and their output can get mixed up. Let each write to its own file.

## Pipes, redirections and several commands

`xargs` runs one program, not a line of shell. For more, run a small shell; the name arrives as `$1`:

```run
xargs -I {} bash -c 'echo "${1^}" > "$1.txt"' _ {} < cities.txt
cat oslo.txt leeds.txt
```

```output
Oslo
Leeds
```

The `_` fills the place of `$0`. Don't write `{}` inside the script itself: a name with a quote or a
`$( )` in it would be run as code. If it gets longer than this, a `while read` loop is easier to read.

## Nothing to do

With empty input, GNU `xargs` still runs the command once, without a name. `-r` prevents that:

```run
grep -l sofa invoices/*.txt | xargs echo 'found in:'
grep -l sofa invoices/*.txt | xargs -r echo 'found in:'
```

```output
found in:
```

## Recipes

```sh
# Replace text in all files that contain it
grep -rlZ 'old text' site | xargs -0 -r sed -i 's/old text/new text/g'
# Delete the files named in a list (look first: xargs -d '\n' echo rm < list.txt)
xargs -d '\n' rm -- < list.txt
# Put a list on one line, and remove extra spaces
xargs < cities.txt
# Too many files for one command ("Argument list too long"); look first with echo rm
printf '%s\0' *.log | xargs -0 rm --
```

`printf` is part of Bash, so the limit doesn't apply to it, and `xargs` splits the list into runs that fit.

`find … -exec COMMAND {} +` does the same as `find … -print0 | xargs -0 COMMAND` and is shorter. `xargs` is
for lists that come from elsewhere, and for `-P`.

## In scripts

The exit status is 123 if one of the commands failed, and 127 if the command doesn't exist. `xargs`
carries on after a failure, unless a command exits with 255.

## Usual mistakes

- **`unmatched single quote`**: quotes and backslashes in the input are special, as in `it's.txt`. Use
  `-d '\n'` or `-0`.
- **`xargs -d` doesn't work on a Mac.** Its version has no such option. Turn the line ends into null bytes
  instead: `tr '\n' '\0' < list.txt | xargs -0 …`.
- **`xargs: cd: No such file or directory`.** `xargs` only runs programs. Built-in commands such as `cd`,
  aliases and your functions don't exist for it.
- **`xargs rm` with names that contain spaces** can delete the wrong files. Use `-print0` and `-0`, and
  look with `echo` first.
- **`xargs nano`** can't read the keyboard. Use `xargs -o nano`, or `nano $(…)`.
