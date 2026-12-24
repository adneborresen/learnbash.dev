---
title: How do I convert hexadecimal or binary numbers?
description: "Convert between hexadecimal, binary, octal and decimal in Bash with $(( )), printf and bc, also with leading zeros."
category: Numbers and dates
keywords: [hex to decimal, decimal to hex, binary to decimal, decimal to binary, hex to binary, convert base, "16#ff", "0xff", obase ibase, octal, colour code to rgb]
related: [syntax/arithmetic, commands/bc, commands/printf, commands/xxd, errors/value-too-great-for-base, guides/characters-and-bytes]
exercises: [count-with-the-shell, beyond-whole-numbers]
---

```run
echo "$((16#ff)) $((2#1010))"
printf '%x\n' 255
echo 'obase=2; 10' | bc
```

```output
255 10
ff
1010
```

| From | To | Write |
|---|---|---|
| hexadecimal | decimal | `$((16#ff))` or `$((0xff))` |
| binary | decimal | `$((2#1010))` |
| octal | decimal | `$((8#755))` |
| decimal | hexadecimal | `printf '%x\n' 255`, with `%X` in capitals |
| decimal | octal | `printf '%o\n' 493` |
| decimal | binary | `echo 'obase=2; 10' \| bc` |

`16#` in front of a number says which base it's written in. Bash always prints the result in decimal. For the other
direction there's `printf`, but it has no format for binary, so [`bc`](/commands/bc/) does that.

## The number is in a variable

Inside `$(( ))`, a variable after `16#` needs its `$`. This takes a colour from a web page apart, two digits at a time:

```run
colour=ff8800
red=$((16#${colour:0:2}))
green=$((16#${colour:2:2}))
blue=$((16#${colour:4:2}))
echo "$red, $green, $blue"
printf '#%02x%02x%02x\n' "$red" "$green" "$blue"
```

```output
255, 136, 0
#ff8800
```

If the value already begins with `0x`, you need nothing in front: `size=0x1f; echo "$((size))"` prints 31.

For `bc`, use double quotes, or it gets the name instead of the number. `$( )` keeps a result for later:

```run
number=10
binary=$(echo "obase=2; $number" | bc)
echo "$number is $binary"
```

```output
10 is 1010
```

## With leading zeros

The width comes after the `%`. The result of `bc` is a row of ordinary digits for `printf`, so `%d` can fill it up:

```run
printf '%04x\n' 255
printf '%08d\n' "$(echo 'obase=2; 10' | bc)"
```

```output
00ff
00001010
```

This works for up to 19 binary digits.

## Between hexadecimal and binary

`ibase` is the base of the input, `obase` that of the output. Write `obase` first, and the digits in capitals:

```run
echo 'obase=2; ibase=16; 1F' | bc
echo 'obase=16; ibase=2; 11111' | bc
```

```output
11111
1F
```

After `ibase=2`, `bc` reads every number as binary, also the one behind `obase=`. `ibase=2; obase=16` gives a wrong
result without any message.

## Without `bc`

For numbers from 0 to 255, let Bash write down all combinations of eight digits, and pick the one you need:

```run
bits=({0..1}{0..1}{0..1}{0..1}{0..1}{0..1}{0..1}{0..1})
echo "${bits[10]}"
```

```output
00001010
```

[`{0..1}`](/syntax/brace-expansion/) eight times in a row gives `00000000`, `00000001` and so on, in the right order.

## Usual mistakes

- **`$((ff))`** is 0. Without `16#`, Bash takes `ff` for the name of a variable that isn't set.
- **`$((16#$n))` with `0x1f` in `n`**: [value too great for base](/errors/value-too-great-for-base/). Remove the `0x`
  first: `$((16#${n#0x}))`.
- **`echo 'ibase=16; ff' | bc`** prints 0. In small letters, `ff` is a variable for `bc` too. Make them large first:
  `${n^^}`.
- **A zero in front**, as in `$((010))`, means octal: the result is 8. `$((10#010))` is 10.
- **Very large numbers.** `$((16#ffffffffffffffff))` is -1, because Bash calculates with 64 bits. `bc` has no such limit.
- **Text instead of numbers.** To see the bytes of a word or a file in hexadecimal, use [`xxd`](/commands/xxd/).
