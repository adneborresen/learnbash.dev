---
title: "Redirect input: `<`"
description: Let a command read its input from a file instead of the keyboard, with a less-than sign.
category: Input and output
keywords: [read from file, input from file, stdin, standard input, less than sign, feed a file to a command]
related: [syntax/redirect-output, syntax/here-document, syntax/here-string, syntax/pipe, syntax/read-lines]
exercises: [feed-a-file, line-by-line]
setup: |
  printf 'Desk 140\nLamp 25\nSofa 700\n' > prices.txt
---

## Give a command a file to read

```run
tr 'a-z' 'A-Z' < prices.txt
```

```output
DESK 140
LAMP 25
SOFA 700
```

`tr` can't open files. It only reads its **input**, which normally comes from the keyboard. `< prices.txt` connects
the input with the file. The file itself isn't changed.

## File name or `<`?

Many commands accept both. The result differs in one point: with `<`, the command doesn't know the file's name.

```run
wc -l prices.txt
wc -l < prices.txt
```

```output
3 prices.txt
3
```

That's handy in scripts, where you want only the number: `lines=$(wc -l < prices.txt)`.

When a command takes file names, giving the name is usually the better choice: its error messages can then say
which file they are about.

## Input and output together

```run
sort -k 2 -n < prices.txt > by-price.txt
cat by-price.txt
```

```output
Lamp 25
Desk 140
Sofa 700
```

`cat prices.txt | sort` does the same as `sort < prices.txt`, with one more program. Both are fine at the prompt.

## The input of a whole loop

After `done`, `<` belongs to the loop. Every `read` in it takes the next line:

```run
while read -r product price; do
  echo "$product costs $price"
done < prices.txt
```

```output
Desk costs 140
Lamp costs 25
Sofa costs 700
```

More about this in [Read lines](/syntax/read-lines/).

## Input that isn't a file

| Written | The input is |
|---|---|
| `< file` | a file |
| `<< END` | the following lines, up to `END` ([here-document](/syntax/here-document/)) |
| `<<< "text"` | this text ([here-string](/syntax/here-string/)) |
| `< <(command)` | the output of a command ([process substitution](/syntax/process-substitution/)) |
| `< /dev/null` | nothing at all |

The last one helps when a command in a loop or a cron job must not wait for the keyboard.

## Usual mistakes

- **The command seems to hang.** Without `<` and without a file name, it reads from the keyboard. Press Ctrl+D to
  end the input, or Ctrl+C to stop.
- **`No such file or directory` with Bash's name in front:** the shell opens the file, before the command starts.
  Check the name and the folder you're in.
- **`command < a.txt b.txt`** reads `a.txt` as the input, and `b.txt` becomes an argument. For several files, use
  `cat a.txt b.txt | command`.
- **`command < in.txt > in.txt`** empties the file before it is read. Write to another file.
- **`rm < list.txt`** deletes nothing and says `missing operand`. `rm` wants names as arguments. To turn lines
  into arguments, use [`xargs`](/commands/xargs/).
