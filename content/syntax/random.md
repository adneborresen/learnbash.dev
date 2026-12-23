---
title: "Random number: `$RANDOM`"
description: "Every time you read RANDOM, Bash gives another number from 0 to 32767. With % you get a range of your own."
category: Variables and expansion
keywords: [random number, dice, pick a random line, shuffle, random password, random string, coin, random between two numbers, uuid, guid, unique id]
related: [commands/shuf, syntax/arithmetic, syntax/arrays, syntax/special-variables, commands/sleep, guides/fun-in-the-terminal]
exercises: [guess-the-number]
setup: |
  printf 'Ada\nBo\nChen\nDana\n' > team.txt
---

## A number in a range

`$RANDOM` is a whole number from 0 to 32767, a new one each time. `%` gives the remainder of a division, so
`RANDOM % 6` is a number from 0 to 5. Add 1 for a dice:

```run
echo "You rolled $((RANDOM % 6 + 1))"
```

```output
You rolled …
```

For any range from `min` to `max`:

```run
min=10
max=20
echo $((RANDOM % (max - min + 1) + min))
```

```output
…
```

The `+ 1` makes `max` itself possible.

## Larger numbers

32767 is the limit of `$RANDOM`. `shuf` has none, and it's as easy to read:

```run
shuf -i 1-1000000 -n 1
```

```output
…
```

`-i` is the range, `-n 1` means one number. Since version 5.1, Bash also has `$SRANDOM`, with values up to
4294967295.

## Pick something from a list

From the lines of a file, with [`shuf`](/commands/shuf/):

```run
shuf -n 1 team.txt
```

```output
…
```

From an [array](/syntax/arrays/), with a random index:

```run
colours=(red green blue)
echo "${colours[RANDOM % ${#colours[@]}]}"
```

```output
…
```

## Wait a random time

When many machines start the same job at the same minute, they all ask the server at once. A random pause
spreads them out:

```sh
sleep $((RANDOM % 300))
./download-prices.sh
```

## The same numbers again

A value assigned to `RANDOM` is a starting point. After it, the same numbers follow every time, which is useful
for tests. Other versions of Bash may give different ones.

```run
RANDOM=42
echo $((RANDOM % 100)) $((RANDOM % 100))
RANDOM=42
echo $((RANDOM % 100)) $((RANDOM % 100))
```

```output
72 94
72 94
```

## Passwords

`$RANDOM` can be guessed. Take passwords, keys and tokens from the system's own source instead:

```run
tr -dc 'A-Za-z0-9' < /dev/urandom | head -c 20; echo
```

```output
…
```

`tr -dc` deletes everything except these characters, and `head` stops after 20 of them. On a Mac, `tr` may
complain about an `Illegal byte sequence`; write `LC_ALL=C tr` there. For a file name that
nobody else uses, take [`mktemp`](/commands/mktemp/).

## An id that nobody else has

A UUID is a random number of 128 bits in a fixed form. It's so long that two machines never make the same one, without asking each other.
Linux gives you a new one each time you read this file:

```run
cat /proc/sys/kernel/random/uuid
```

```output
…-…-4…-…-…
```

On a Mac, the command is `uuidgen`. Many Linux systems have it too.

## Usual mistakes

- **`$RANDOM % 6`** outside of `$(( ))` prints a number, a percent sign and a 6. The calculation needs the
  brackets.
- **`RANDOM % 6` for 1 to 6.** It gives 0 to 5. Add 1.
- **The same value twice.** Each `$RANDOM` is a new number. To use one several times, keep it:
  `roll=$((RANDOM % 6 + 1))`.
- **`$RANDOM` in `sh`** is empty in many shells, for example in `dash`. Use `shuf` or start the script with
  `#!/bin/bash`.
