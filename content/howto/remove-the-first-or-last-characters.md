---
title: How do I remove the first or last characters of a text?
description: Cut a number of characters off the beginning or the end of a Bash variable, or of every line in a file.
category: Text and variables
keywords: [remove last character, remove first character, substring, chop string, strip trailing slash, remove quotes from string, truncate string, delete last n characters]
related: [syntax/string-operations, syntax/parameter-expansion, commands/cut, commands/sed, howto/trim-spaces]
exercises: [pieces-of-text]
setup: |
  printf 'INV-2026-0042\nINV-2026-0043\n' > invoices.txt
---

```sh
rest=${text:3}       # without the first 3 characters
rest=${text:0:-3}    # without the last 3 characters
```

The first number says how many characters to leave out at the beginning, the second how many to take. If the second
is negative, it means "up to this many before the end".

```run
invoice=INV-2026-0042
echo "${invoice:4}"
echo "${invoice:0:-5}"
```

```output
2026-0042
INV-2026
```

The variable itself doesn't change. To shorten it, assign the result: `invoice=${invoice:4}`.

`${invoice:0:-5}` needs Bash 4.2, so it fails with the old one on a Mac. `${invoice%?????}` works there and in `sh`:
it removes five characters, one for each question mark. For a single one, `${text%?}` is the shortest way anyway.

## Only if it's a certain character

`#` removes something at the beginning, `%` at the end, and only if it's really there:

```run
folder=/srv/shop/
echo "${folder%/}"
value='"San José"'
value=${value#\"}
value=${value%\"}
echo "$value"
```

```output
/srv/shop
San José
```

The first one removes a slash at the end, the other two the quotes around a value.

## Keep the first or last characters

```run
echo "${invoice:0:3}"
echo "${invoice: -4}"
```

```output
INV
0042
```

The space before the minus is needed. Without it, `:-` means a [default value](/syntax/default-values/). If the text is
shorter than 4 characters, `${invoice: -4}` is empty.

## Every line of a file

```run
sed -E 's/^.{4}//' invoices.txt
sed -E 's/.{5}$//' invoices.txt
```

```output
2026-0042
2026-0043
INV-2026
INV-2026
```

A dot is any character, and the number in curly brackets says how many of them. `cut -c 5-` also leaves out the
first four, but many versions of `cut` count bytes, and an `é` has two.

## Usual mistakes

- **`substring expression < 0`**: the text is shorter than what you wanted to cut off. Check `${#text}`, its
  length, first. `${text%???}` gives no error, and leaves a text that's too short as it is.
- **`${text%3}`** doesn't remove 3 characters, but the digit 3, if it's the last one.
- **Removing a line break at the end.** That's rarely needed, because `$( )` already does it.
