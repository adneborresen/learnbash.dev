---
id: fizzbuzz
title: Fizz, buzz
kind: script
level: Easy
topics: [loops, conditions]
check: state
edit: [fizzbuzz.sh]
---

## Task

An old counting game for children, and a famous question in job interviews. Write `~/fizzbuzz.sh`,
so that `./fizzbuzz.sh NUMBER` counts from 1 up to that number, one per line, with these exceptions:

| Instead of | it prints |
|---|---|
| a multiple of 3 | `Fizz` |
| a multiple of 5 | `Buzz` |
| a multiple of both | `FizzBuzz` |

For example, `./fizzbuzz.sh 6` prints

```
1
2
Fizz
4
Buzz
Fizz
```

Without an argument, or with one that isn't a whole number (`./fizzbuzz.sh ten`), the script
explains itself on the error output, prints nothing on the normal output and ends with exit status 1.

The file is there already, with a comment that says how it is used. Write the rest with the editor
above the terminal or with `nano ~/fizzbuzz.sh`.

## Hint 1

Start with a loop that only prints the numbers. Then decide, for each number, which of the four
things to print. Think about 15: it is a multiple of 3, of 5 and of both. Which question has to
come first?

## Hint 2

`for ((i = 1; i <= $1; i++))` counts up to the first argument, and `((i % 3 == 0))` is true if
dividing by 3 leaves nothing over. Ask for "both" first, then for 3, then for 5, with `if`, `elif`
and `else`. Before the loop, `[[ $1 =~ ^[0-9]+$ ]]` tells you whether the argument consists of
digits only.

## Explanation

The heart of the script is one decision with four outcomes:

```sh
for ((i = 1; i <= $1; i++)); do
  if ((i % 15 == 0)); then
    echo FizzBuzz
  elif ((i % 3 == 0)); then
    echo Fizz
  elif ((i % 5 == 0)); then
    echo Buzz
  else
    echo "$i"
  fi
done
```

`%` gives the rest of a division, so `i % 3 == 0` means "a multiple of 3". A multiple of both 3 and
5 is a multiple of 15.

The usual mistake is the order. `if … elif` stops at the first test that is true. If the test for 3
comes first, 15 is `Fizz` and nothing asks any further. The special case goes before the general
ones.

The second trap is the counting itself. `for i in {1..$1}` runs only once, with the text `{1..6}`,
because Bash expands the braces before it fills in the variable.

And the argument? In `(( ))`, a word like `ten` counts as the name of a variable. That variable isn't
set, so its value is 0, and the loop quietly does nothing. The script has to check the argument
itself.

Another way builds the word piece by piece and needs no test for "both":

```sh
word=""
((i % 3 == 0)) && word=Fizz
((i % 5 == 0)) && word+=Buzz
echo "${word:-$i}"
```

`${word:-$i}` is the word, or the number if the word is still empty.
