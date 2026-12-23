---
title: "Redirect errors: `2>`, `2>&1`, `&>`"
description: Save, hide or search a command's error messages, alone or together with its normal output.
category: Input and output
keywords: [stderr to file, "2>&1", redirect stderr and stdout, hide error messages, save errors, standard error, log everything, write to stderr, print to stderr, echo to stderr]
related: [syntax/redirect-output, syntax/dev-null, syntax/pipe, commands/tee, guides/output-errors-and-pipes]
exercises: [two-kinds-of-output, everything-in-one-log, filter-the-errors, say-when-it-fails]
setup: |
  cat > nightly.sh <<'EOF'
  #!/bin/bash
  echo "copied 12 files"
  echo "error: sofa.jpg is damaged" >&2
  echo "finished"
  EOF
  chmod +x nightly.sh
---

## In short

| Written | Normal output | Errors |
|---|---|---|
| `command > out.txt` | file | screen |
| `command 2> errors.txt` | screen | file |
| `command > out.txt 2> errors.txt` | one file | another file |
| `command > all.txt 2>&1` | file | same file |
| `command &> all.txt` | file | same file (Bash) |
| `command 2> /dev/null` | screen | thrown away |

## Two streams

A program has two ways out. Results go to the normal output, number 1. Error messages go to the error output,
number 2. On the screen you see both:

```run
./nightly.sh
```

```output
copied 12 files
error: sofa.jpg is damaged
finished
```

`2>` takes the errors only. There must be no space between the `2` and the `>`:

```run
./nightly.sh 2> errors.txt
cat errors.txt
```

```output
copied 12 files
finished
error: sofa.jpg is damaged
```

As with `>`, the file is replaced. `2>>` adds to the end.

## Everything into one file

```run
./nightly.sh > nightly.log 2>&1
cat nightly.log
```

```output
copied 12 files
error: sofa.jpg is damaged
finished
```

`2>&1` means: send number 2 to where number 1 goes *now*. The `&` says that 1 is a number of a stream and not
the name of a file.

The order matters. Bash works from left to right. Here number 2 is sent to the screen, where number 1 still
goes, and only then is number 1 changed:

```run
./nightly.sh 2>&1 > nightly.log
```

```output
error: sofa.jpg is damaged
```

In Bash, `&>` does both at once, and `&>>` adds to the end:

```run
./nightly.sh &>> nightly.log
wc -l < nightly.log
```

```output
5
```

Two lines were in the file before, and three were added.

Not every `sh` knows `&>`. On Debian and Ubuntu, `sh` runs the command in the background instead, and the file
stays empty. So in cron jobs and in scripts for `sh`, write `> file 2>&1`.

## Errors through a pipe

A pipe only carries the normal output. To search the errors as well, join them first:

```run
./nightly.sh 2>&1 | grep -c error
```

```output
1
```

`|&` is Bash's short form of `2>&1 |`. To send *only* the errors on:
`./nightly.sh 2>&1 > /dev/null | grep damaged`.

To save everything and see it at the same time, use [`tee`](/commands/tee/): `./nightly.sh 2>&1 | tee nightly.log`.

## Swap the two

`$( )` and the pipe take the normal output. Sometimes you want the errors there, and the normal output still on the screen:

```run
errors=$(./nightly.sh 3>&1 1>&2 2>&3)
echo "In the variable: $errors"
```

```output
copied 12 files
finished
In the variable: error: sofa.jpg is damaged
```

Read it from the left. `3>&1`: the new number 3 remembers where the output goes. `1>&2`: the output goes where the errors go. `2>&3`: the errors go
where 3 remembers. It's the way to swap two cups: you need a third one.

## Your own error messages

`>&2` sends a command's output to the error output. Use it for all messages of a script that aren't its result:

```run
echo "error: no such product" >&2
```

```output
error: no such product
```

It looks the same on the screen, but `script.sh > result.txt` keeps the message visible.

## A whole script

`exec` with a redirection and no command applies from that line on:

```sh
#!/bin/bash
exec > /var/log/nightly.log 2>&1
echo "this goes into the log"
```

## Usual mistakes

- **`2>1`** creates a file called `1`. Write `2>&1`.
- **`2>&1 > file`**: the wrong way round, see above.
- **`command 2 > file`**, with a space: `2` becomes an argument, and `>` takes the normal output.
- **`> log 2> log`** opens the file twice, and the two streams overwrite each other. Use `> log 2>&1`.
- **Errors sent to `/dev/null` to get rid of them.** Then nobody learns that something went wrong. Hide only
  messages you know and expect.
