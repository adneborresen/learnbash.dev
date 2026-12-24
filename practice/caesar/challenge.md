---
id: caesar
title: A secret message
kind: script
level: Medium
topics: [text, variables]
check: state
edit: [caesar.sh]
---

## Task

Julius Caesar hid his messages by replacing each letter with the one three places further on in the
alphabet. Write `~/caesar.sh`, which does this with the text on its standard input, for any number
of places from 1 to 25:

```sh
echo 'Meet me at 6, Zoe.' | ./caesar.sh 3
```

```
Phhw ph dw 6, Crh.
```

- After `z` it goes on with `a`, and after `Z` with `A`. Capital letters stay capital.
- Everything that isn't a letter from A to Z stays as it is: digits, punctuation, spaces, empty
  lines.
- With `-d` in front of the number, it turns the text back: `./caesar.sh -d 3` makes the first
  message out of the second.
- If the number is missing or isn't a whole number from 1 to 25, there is a message on the error
  output, nothing on the normal output, and exit status 1.

Somebody has left you a message in `~/letter.txt`, moved by 7 places. Your script can turn it back.

## Hint 1

There is a program that replaces every character of one list with the character in the same place of
another list. So the work is to make the second list: the alphabet, but starting a few letters
later, with the skipped letters at its end.

## Hint 2

With `alphabet=abcdefghijklmnopqrstuvwxyz`, the moved one is `${alphabet:n}${alphabet:0:n}`, and
`${moved^^}` is the same in capitals. `tr "$alphabet" "$moved"` replaces the small letters. To turn
the text back, swap the two lists. If the first argument is `-d`, remember that and use `shift`, so
that the number is `$1` either way.

## Explanation

For 3 places, the two lists are

```
abcdefghijklmnopqrstuvwxyz
defghijklmnopqrstuvwxyzabc
```

and `tr` replaces each character of the first with the one below it. `${alphabet:n}` is everything
from position `n` on, `${alphabet:0:n}` the first `n` letters:

```sh
moved=${alphabet:n}${alphabet:0:n}
tr "$alphabet${alphabet^^}" "$moved${moved^^}"
```

`tr` reads standard input all by itself, so there is no loop. Digits, spaces and line ends aren't in
the first list and pass through untouched. A loop with `read` could do it as well, but it would need
`IFS=` and `-r` to leave the text alone, it would lose a last line that doesn't end with a newline,
and it would be much slower.

To decode, the lists change places: `tr "$moved" "$alphabet"`. Moving back by 3 is also the same as
moving on by 23, because 26 places are once around the alphabet. So one line is enough:

```sh
[ "$decode" = yes ] && n=$((26 - n))
```

The usual mistake is to forget the way round: `tr a-z d-z` has nothing for the last three letters.
GNU `tr` then repeats the last character of the shorter list, and `x`, `y` and `z` all become `z`.
That can't be decoded any more.

As a secret, this is worth nothing: there are only 25 keys to try, and now you have the script for
it. With a number of 13, encoding and decoding are the same. That is known as ROT13 and was used to
hide the endings of jokes.
