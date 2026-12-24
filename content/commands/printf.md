---
title: printf
description: Prints text and numbers in exactly the form you want, for example in columns or with two decimals.
category: Working with text
keywords: [format numbers, leading zeros, two decimals, align columns, print without newline, pad string, round number, printf vs echo, echo or printf, print tab, print a tab]
usage: printf [-v VAR] FORMAT [ARGUMENT]...
options:
  - flags: ["-v"]
    arg: VAR
    text: Put the result into this variable instead of printing it.
related: [commands/echo, commands/awk, commands/column, commands/numfmt, commands/date]
exercises: [neat-columns, wordcount-table]
setup: |
  printf 'lamp,12,24.9\ndesk,104,1180\nchair,3,45.5\n' > stock.csv
---

## Fill values into a text

The first argument is the format. Each `%s` in it is replaced by the next argument, and `\n` ends the
line. Nothing is added by itself, unlike with `echo`:

```run
printf 'Hello %s, your order %s is ready.\n' Ada 1007
```

```output
Hello Ada, your order 1007 is ready.
```

Put the format in single quotes.

| In the format | Prints |
|---|---|
| `%s` | text |
| `%d` | a whole number |
| `%.2f` | a number with 2 decimals |
| `%x`, `%o` | a number in hexadecimal, in octal |
| `%%` | a percent sign |
| `\n`, `\t` | a new line, a tab |

## Leading zeros and decimals

```run
printf '%03d\n' 7
printf '%.2f\n' 24.9
printf '%.0f\n' 24.9
```

```output
007
24.90
25
```

`%03d` means at least 3 digits, filled up with zeros. `%.2f` rounds to 2 decimals. Exactly half goes to
the even neighbour: `%.0f` makes 2 out of 2.5, and 4 out of 3.5.

## Columns

A number after the `%` is the smallest width. With a dash the text is on the left, without it on the
right. The format is used again as long as there are arguments left:

```run
printf '%-8s %5d %9.2f\n' lamp 12 24.9 desk 104 1180 chair 3 45.5
```

```output
lamp        12     24.90
desk       104   1180.00
chair        3     45.50
```

The same with the lines of a file:

```run
while IFS=, read -r name stock price; do
  printf '%-8s %5d %9.2f\n' "$name" "$stock" "$price"
done < stock.csv
```

```output
lamp        12     24.90
desk       104   1180.00
chair        3     45.50
```

`%.10s` cuts text after 10 characters, `%-10.10s` cuts and fills up.

## One line for each argument

Because the format repeats, this prints a list, one entry per line:

```run
printf '%s\n' lamp 'oak desk' chair
```

```output
lamp
oak desk
chair
```

With an array it is `printf '%s\n' "${names[@]}"`. And to draw a line of 20 dashes:

```run
printf '%.0s-' {1..20}; echo
```

```output
--------------------
```

## Into a variable

```run
number=7
printf -v file 'photo-%03d.jpg' "$number"
echo "$file"
```

```output
photo-007.jpg
```

`-v` belongs to Bash's own `printf`. In other shells write `file=$(printf …)`.

## Today's date

Bash can print the date without starting `date`, in the same way as `date +%Y-%m-%d`. `-1` means now.
This needs Bash 4.2 or newer; the one that comes with a Mac is older.

```run
printf 'Report of %(%Y-%m-%d)T\n' -1
```

```output
Report of 20…
```

## Print any text safely

`printf '%s\n' "$text"` prints everything as it is. `echo "$text"` doesn't, if the text happens to be `-n`
or `-e`. `%q` puts quotes or backslashes in, so that the shell can read the text again:

```run
printf '%q\n' 'price list (new).csv'
```

```output
price\ list\ \(new\).csv
```

## Usual mistakes

- **The prompt is on the same line as the output.** The `\n` at the end is missing.
- **`printf "$text"`** goes wrong as soon as there's a `%` or a backslash in the text. The text isn't the
  format: write `printf '%s\n' "$text"`.
- **`invalid octal number`**: a number that starts with 0, such as `08`, is read as octal. Write
  `$((10#$month))` to say that it's an ordinary one.
- **`invalid number`** for `%d`: it's not a whole number. `%d` doesn't round `3.7`; use `%.0f`.
- **`printf '-x\n'`** ends with `invalid option`. Write `printf -- '-x\n'` or `printf '%s\n' '-x'`.
- **A column shifts where a word has an accent.** The width counts bytes, and é has two. `column -t` counts
  characters.
- **A comma in the number.** `24,90` is only understood where the language settings use a decimal comma,
  and there `24.90` isn't. `LC_ALL=C` always wants the point.
