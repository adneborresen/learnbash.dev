---
title: How do I repeat a character or draw a line?
description: Print a character many times in Bash, for a line under a heading or across the whole terminal.
category: Text and variables
keywords: [repeat string, print character n times, horizontal line, draw a line, underline a title, separator line, row of dashes, multiply string, center text, centre text]
related: [commands/printf, syntax/string-operations, syntax/brace-expansion, howto/show-progress, howto/print-in-colour]
exercises: [neat-columns]
---

```run
printf -v line '%*s' 30 ''
echo "${line// /-}"
```

```output
------------------------------
```

`%*s` prints an empty text in a field that is 30 wide, which gives 30 spaces. `-v line` stores them. Then
`${line// /-}` replaces every space with a dash.

The number can come from a variable, and the replacement can be longer than one character:

```run
width=10
printf -v line '%*s' "$width" ''
echo "${line// /=-}"
```

```output
=-=-=-=-=-=-=-=-=-=-
```

## A line as long as the title

Replace every character of the title. `?` stands for any one:

```run
title="Stock on Monday"
echo "$title"
echo "${title//?/=}"
```

```output
Stock on Monday
===============
```

## Across the whole terminal

`tput cols` prints how many characters fit in a row:

```sh
printf -v line '%*s' "$(tput cols)" ''
echo "${line// /-}"
```

Without a terminal, for example in a cron job, there's no width to ask for, and `tput` guesses 80 or fails. For a log,
use a fixed number.

## A title in the middle

Give `printf` a field that ends where the title should end: half of the row, and half of the title.

```run
title="Stock on Monday"
width=40
printf '%*s\n' $(((width + ${#title}) / 2)) "$title"
```

```output
            Stock on Monday
```

`${#title}` is the number of characters. For the whole terminal, take `width=$(tput cols)`.

## In one command

With a number that you can write down, this is enough:

```run
printf '%.0s-' {1..30}; echo
```

```output
------------------------------
```

`{1..30}` gives `printf` 30 arguments, and it uses its format once for each. `%.0s` prints zero characters of the
argument, so only the dash is left.

## Repeat a whole line

`yes` prints a line for ever, until `head` has enough:

```run
yes "desk lamp,29" | head -n 3
```

```output
desk lamp,29
desk lamp,29
desk lamp,29
```

## Usual mistakes

- **`printf '-%.0s' {1..30}`** ends with `invalid option`, because the format begins with a dash. Write `%.0s-`.
- **`{1..$width}`** doesn't count: braces are handled before variables. Use the first form.
- **`${line// /&}`**: since Bash 5.2, `&` stands for what was found, here the space. Put it in quotes: `${line// /"&"}`.
