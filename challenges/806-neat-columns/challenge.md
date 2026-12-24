---
id: neat-columns
title: Neat columns
module: data-in-bash
concept: "Lining up output with printf"
introduces: [printf]
reuses: [echo, read, while, "<", "done >", quoted variables]
check: state
edit: [stock-list.sh]
---

## Story

Every Monday, Paulo prints the stock list with `~/stock-list.sh` and hangs it up beside the storeroom
door. The numbers stand wherever the product's name happens to end, so they are hard to compare. Last
week he read 1250 as 125 and ordered mugs that nobody needs.

## Goal

Change `~/stock-list.sh` so that its output has two neat columns. It must look like this, and the
first line belongs to it:

```
Product              Stock
Enamel mug            1250
Tea tray                 4
Blanket, 100% wool      35
```

- The product comes first, filled up with spaces to a width of **20 characters**.
- Then there is one space.
- The number is **5 characters** wide, with the spaces in front of it, so that the last digits are
  below each other. The word `Stock` is just as wide.

The products are in `~/stock.txt`, one per line: the number, a space, the name. The list changes every
week, so take everything from the file. Leave the file as it is.

## Hint 1

`echo` only prints what it gets, one word after another. You would have to count the missing spaces
yourself. There is another command that prints, and it takes a pattern for the whole line, with the
width of every column.

## Hint 2

`printf '%-20s %5d\n' "$name" "$number"` prints one line. The part in single quotes is the pattern.
`%-20s` is a place for text, 20 wide, starting on the left. `%5d` is a place for a whole number, 5 wide,
standing on the right. The values follow in the same order. `\n` ends the line; unlike `echo`, `printf`
doesn't do that by itself.

## Hint 3

Only the two lines with `echo` change. The one in the loop becomes:

```sh
printf '%-20s %5d\n' "$name" "$count"
```

The title has two texts, so both places need an `s`: `printf '%-20s %5s\n' Product Stock`.

## Explanation

**`printf`** gets a pattern, the *format*, and then the values that go into it. The text in the format
is printed as it is. Each place that begins with `%` takes the next value, and `\n` is a line break.
The brackets here show where the spaces are:

```
printf '[%s]\n' mug        [mug]           text
printf '[%10s]\n' mug      [       mug]    10 wide, spaces in front
printf '[%-10s]\n' mug     [mug       ]    10 wide, spaces behind
printf '[%d]\n' 42         [42]            a whole number
printf '[%5d]\n' 42        [   42]         5 wide, spaces in front
printf '[%05d]\n' 42       [00042]         5 wide, zeros in front
```

Text usually looks best on the left and numbers on the right, so that ones stand below ones and
tens below tens. For a percent sign, write `%%`.

The width is a minimum. A name with 26 letters isn't cut off; it pushes its number to the right.
`%-20.20s` would also cut it at 20.

The most common mistake is to put the values into the format:

```sh
printf "$name $count\n"
```

That works until a product is called `Blanket, 100% wool`. `printf` takes `% w` for a place, complains
about an `invalid format character` and stops in the middle of the line. So keep the format in single
quotes, with nothing in it but your own text, and pass the values after it.

Three more things to know:

- Without `\n`, the next output continues on the same line.
- `%d` insists on whole numbers. For `12.5` or `08` it prints an error message. If you aren't sure, use
  `%5s`: for a column, a number may just as well be text.
- The width counts bytes. A name with an `ë` or `ñ` comes out one space too short, because such a letter
  takes two.

`printf` is also the safer `echo`. `echo "$text"` is confused by a text such as `-n`, which it takes for
an option. `printf '%s\n' "$text"` prints whatever it gets.
