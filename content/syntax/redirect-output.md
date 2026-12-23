---
title: "Redirect output: `>` and `>>`"
description: Write what a command prints to a file, replacing its contents with > or adding to the end with >>.
category: Input and output
keywords: [save output to file, write to file, append to file, output to text file, greater than, overwrite file, empty a file, redirection]
related: [syntax/redirect-errors, syntax/redirect-input, commands/tee, syntax/pipe, syntax/here-document]
exercises: [save-the-evidence, write-the-report, group-the-output]
setup: |
  printf 'lamp 25\ndesk 140\nsofa 700\n' > prices.txt
  printf 'first line\n' > notes.txt
---

## Save output to a file

```run
sort prices.txt > sorted.txt
cat sorted.txt
```

```output
desk 140
lamp 25
sofa 700
```

Nothing appears on the screen: the output went into `sorted.txt`. The file is created if it doesn't exist.

**If it exists, `>` replaces everything in it**, without a question. The old contents can't be brought back.

To see the output *and* save it, send it through [`tee`](/commands/tee/): `sort prices.txt | tee sorted.txt`.

## Add to the end

`>>` keeps what is there and adds the output below:

```run
echo "second line" >> notes.txt
cat notes.txt
```

```output
first line
second line
```

`>>` creates the file too, so it's the safer habit for logs and notes.

## Several commands into one file

Put them in braces. The file is opened once, so a single `>` is right:

```run
{
  echo "Price list"
  sort prices.txt
} > report.txt
cat report.txt
```

```output
Price list
desk 140
lamp 25
sofa 700
```

The same works for a whole loop: `for …; do …; done > report.txt`.

## Error messages stay on the screen

`>` only takes the normal output. Error messages are a second stream, on purpose, so that they don't disappear
in a file:

```run
cat prices.txt missing.txt > all.txt
```

```output
cat: missing.txt: No such file or directory
```

To save these as well, write `> all.txt 2>&1`. See [Redirect errors](/syntax/redirect-errors/).

## Don't overwrite by accident

With `noclobber` on, `>` refuses to replace a file. `>|` does it anyway:

```run
set -o noclobber
echo "new" > notes.txt
echo "new" >| notes.txt
set +o noclobber
```

```output
-bash: notes.txt: cannot overwrite existing file
```

To have this at every prompt, put `set -o noclobber` into `~/.bashrc`. In a script, you can also check first
whether the file [exists](/syntax/file-tests/).

## Empty a file

```run
> notes.txt
wc -c notes.txt
```

```output
0 notes.txt
```

Without a command, `>` only opens the file, and opening empties it. In scripts you often see `: > notes.txt`,
where `:` is a command that does nothing. That way it also works in Zsh.

## Where the redirection stands

Its place in the line doesn't matter: `> out.txt sort prices.txt` is the same as `sort prices.txt > out.txt`.
A space after `>` is optional. The file is never an argument of the command; `sort` doesn't even know its name.
Only the order of several redirections counts, as in `> all.txt 2>&1`.

## Usual mistakes

- **Reading and writing the same file.** The shell empties the file *before* the command starts, so nothing is
  left to read:

```run
sort prices.txt > prices.txt
wc -l prices.txt
```

```output
0 prices.txt
```

Write to a new file and rename it: `sort prices.txt > new.txt && mv new.txt prices.txt`. `sort -o` and `sed -i`
can change a file in place.

- **`>` in a loop** (`do echo "$x" > out.txt; done`) leaves only the last line. Put `> out.txt` after `done`.
- **`sudo echo "…" > /etc/motd`** gives `Permission denied`: your own shell opens the file, not `sudo`. Write
  `echo "…" | sudo tee /etc/motd > /dev/null`.
- **[`ambiguous redirect`](/errors/ambiguous-redirect/)**: the name after `>` is in a variable that is empty or
  contains spaces. Quote it: `> "$file"`.
