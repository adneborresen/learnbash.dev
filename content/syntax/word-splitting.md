---
title: "Word splitting: `$name` without quotes"
description: Without quotes, Bash cuts the value of a variable at spaces and replaces wildcards in it. Quotes prevent both.
category: Variables and expansion
keywords: [unquoted variable, IFS, spaces in file names, SC2086, split string, too many arguments, field separator, word splitting]
related: [syntax/quoting, guides/filenames-with-spaces, syntax/arrays, syntax/glob, errors/too-many-arguments]
exercises: [keep-it-together, every-argument, split-the-record, report-is-wrong]
setup: |
  printf 'best regards\n' > 'cover letter.txt'
  touch cover.txt letter.txt
---

## What happens

Bash replaces a variable first, and then cuts the result into words. A value with a space becomes two
arguments:

```run
file="cover letter.txt"
printf '<%s>\n' $file
printf '<%s>\n' "$file"
```

```output
<cover>
<letter.txt>
<cover letter.txt>
```

`printf` prints one line for every argument, so it shows what a command really gets.

With `rm $file` this would delete `letter.txt`, a file that you never named. `ls` shows it safely:

```run
ls $file
```

```output
ls: cannot access 'cover': No such file or directory
letter.txt
```

## The rule

Put double quotes around every `$name`, `$1`, `$@` and `$(…)`. If you leave them out, it should be on
purpose.

## Two more surprises

After the splitting, wildcards are replaced as well:

```run
note="* new *"
echo $note
echo "$note"
```

```output
cover letter.txt cover.txt letter.txt new cover letter.txt cover.txt letter.txt
* new *
```

And an empty value disappears completely. The command doesn't get an empty argument, but none:

```run
count() { echo "$# arguments"; }
empty=""
count $empty
count "$empty"
```

```output
0 arguments
1 arguments
```

That's the reason for messages such as `unary operator expected` from `[ $answer = yes ]`.

## Where it doesn't happen

- In an assignment: `copy=$file` is safe.
- In `[[ … ]]` and between `case` and `in`.

Quotes do no harm there, with one exception: on the right side of `==` and `=~` in `[[ … ]]`, a value without
quotes is a pattern, and with quotes plain text. See [comparing strings](/syntax/compare-strings/).

## Where Bash cuts: `IFS`

The variable `IFS` holds the characters at which Bash cuts: space, tab and line break. `read` uses it as well.
Set it for one command to split a line at another character:

```run
IFS=, read -r name city <<< "Ada Holm,Oslo"
echo "$name lives in $city"
```

```output
Ada Holm lives in Oslo
```

In front of `read`, the change only counts for this command. A change on a line of its own affects everything
after it.

## Several words on purpose

To keep a list of options or files in a variable, use an [array](/syntax/arrays/). In `"${options[@]}"` every
element stays one word:

```run
options=(-l -- "cover letter.txt")
wc "${options[@]}"
```

```output
1 cover letter.txt
```

## Usual mistakes

- **`for f in $(ls)`** cuts names at spaces. Write `for f in *`.
- **`for f in $files`** with a list in a text works until the first name with a space. Use an array.
- **Quotes inside the value.** `opts='-name "cover letter.txt"'; find . $opts` doesn't work: quotes in a value
  are ordinary characters. Use an array.
- **In Zsh** variables aren't split, so a line may work in your Mac's terminal and fail in a Bash script. Quote
  in both.
