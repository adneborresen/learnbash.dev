---
title: How Bash reads a line
description: "What Bash does with a line before a command starts, step by step: words, quotes, variables, wildcards, redirections."
category: Understand the shell
keywords: [shell expansion, order of expansion, parsing, expansion rules, tokens, set -x, word splitting]
related: [guides/quoting, syntax/word-splitting, syntax/glob, guides/debug-a-script, guides/where-commands-come-from]
exercises: [keep-it-together, the-interns-logs, watch-it-think]
setup: |
  touch 'blue lamp.txt' bookend.txt notes.md
---

You type a line, and a program starts. In between, Bash rewrites the line. The program never sees
what you typed: it gets a list of finished words. Once you know the steps, most of Bash's surprises
stop being surprises.

## See what a command receives

`printf '<%s>\n'` prints each word it's given in its own brackets. It's the best tool for this
subject:

```run
printf '<%s>\n' one   "two three" $((2 + 2))
```

```output
<one>
<two three>
<4>
```

The spaces between the words are gone, and so are the quotes. The calculation has been done.
`printf` has no way to find out what the line looked like.

`set -x` shows the same for a real command: Bash prints each command as it will run it, after a `+`.

```run
set -x
ls *.txt
set +x
```

```output
+ ls --color=auto 'blue lamp.txt' bookend.txt
'blue lamp.txt'   bookend.txt
+ set +x
```

`ls` was an alias, and `*.txt` has become two names. `ls` knows nothing about stars.

## The steps

1. **Split** the line into words and signs such as `|`, `;`, `>` and `&&`. Quotes hold words
   together.
2. **Look at the first word:** is it a keyword such as `if`, or an alias? An alias is replaced.
3. **Expand braces:** `{a,b}`.
4. **Expand** `~`, `$name`, `$(command)` and `$((…))`, from left to right.
5. **Split again:** the results of step 4 that weren't quoted are cut at spaces, tabs and line ends.
6. **Match file names:** `*`, `?` and `[…]` in unquoted words become the names of files.
7. **Remove the quotes** that you typed.
8. **Redirect:** open the files after `>` and `<`.
9. **Run** the first word as a command, with the other words as its arguments.

Now one at a time, with what follows from it.

## Quotes are read first

Step 1 decides which spaces separate words. Everything inside quotes is one piece, whatever it
contains.

```run
printf '<%s>\n' blue lamp.txt
printf '<%s>\n' "blue lamp.txt"
```

```output
<blue>
<lamp.txt>
<blue lamp.txt>
```

This happens before variables are filled in. So quotes *inside a variable* are ordinary characters:

```run
name='"blue lamp.txt"'
printf '<%s>\n' $name
```

```output
<"blue>
<lamp.txt">
```

It's the reason why a whole command in a variable doesn't work. Use an [array](/syntax/arrays/) or a
[function](/syntax/functions/) for that.

## Braces come before variables

`{1..3}` is expanded in step 3, when `$n` hasn't got its value yet. So this doesn't count:

```run
n=3
echo {1..3}
echo {1..$n}
```

```output
1 2 3
{1..3}
```

In the second line Bash saw no valid range, left the text as it was, and filled in `$n` afterwards.
Use `for ((i = 1; i <= n; i++))` instead.

Braces don't look at files either. They always produce every word, so they can name files that don't
exist yet: `mkdir {2024..2026}`.

## Values are split, unless they're quoted

Step 5 is the one that causes the most trouble. A value that contains a space becomes two words:

```run
file='blue lamp.txt'
printf '<%s>\n' $file
printf '<%s>\n' "$file"
```

```output
<blue>
<lamp.txt>
<blue lamp.txt>
```

And if the value is empty, nothing at all is left of it. With quotes, an empty word stays:

```run
empty=
printf '<%s>\n' before $empty after
printf '<%s>\n' before "$empty" after
```

```output
<before>
<after>
<before>
<>
<after>
```

Double quotes switch off steps 3, 5 and 6, and the `~` in step 4. But `$` still works in them.
That's why the advice is always the same: write `"$name"`. [Quoting](/guides/quoting/) has the whole
story.

## Wildcards are matched last

Step 6 comes after the variables, so a `*` in a value is matched too, if it isn't quoted:

```run
note='* sale *'
echo $note
echo "$note"
```

```output
blue lamp.txt bookend.txt notes.md sale blue lamp.txt bookend.txt notes.md
* sale *
```

If no file matches, Bash leaves the pattern in place and the command gets the star itself:

```run
ls *.pdf
```

```output
ls: cannot access '*.pdf': No such file or directory
```

The names that come out of step 6 aren't split again. That's why `for f in *.txt` is safe with
spaces in names, as long as you write `"$f"` afterwards.

## Assignments are different

After `name=`, steps 3, 5 and 6 don't happen. There's only room for one value, so nothing is split:

```run
copy=$file
echo "$copy"
```

```output
blue lamp.txt
```

Inside `[[ … ]]` values aren't split either. When in doubt, quote: it's never wrong for a single
value.

## Redirections happen before the command starts

By step 9 the files are open, and a file after `>` is already empty. So this loses the text:

```run
echo "keep me" > draft.txt
sort draft.txt > draft.txt
wc -c draft.txt
```

```output
0 draft.txt
```

`sort` found an empty file. Write to a new file and rename it.

For the same reason `sudo echo text > /etc/motd` fails: your shell opens the file, before `sudo`
starts. `echo text | sudo tee /etc/motd` does it.

## A line, worked out

```sh
cp "$dir"/*.txt ~/backup-$(date +%Y) 2> errors.txt
```

1. The words are `cp`, `"$dir"/*.txt`, `~/backup-$(date +%Y)`, and a redirection.
2. `~` becomes `/home/ada`, `$dir` its value, and `$(date +%Y)` runs and becomes `2026`.
3. `*` isn't quoted, so `"$dir"/*.txt` becomes the list of matching files. `$dir` is quoted, so a
   space in it does no harm.
4. `errors.txt` is opened for the error messages.
5. `cp` starts, with only the finished names.

When a line does something odd, go through the steps in this order, or let `set -x` do it for you.
