---
id: palindrome
title: Forwards and backwards
kind: script
level: Easy
topics: [variables, text]
check: state
edit: [palindrome.sh]
---

## Task

A palindrome reads the same forwards and backwards. Write `~/palindrome.sh`, which decides whether a
text is one:

```sh
./palindrome.sh "Never odd or even"     # prints yes
./palindrome.sh "Never even or odd"     # prints no
```

- Only letters and digits count. Spaces, punctuation and the difference between capital and small
  letters are ignored.
- Print `yes` and end with exit status 0, or print `no` and end with exit status 1.
- A text without any letter or digit isn't a palindrome, and neither is no text at all: the answer
  is `no`.

## Hint 1

Don't compare the text as it was given. First make a clean version of it, with only the characters
that count and all in the same case. Then turn that round and compare the two.

## Hint 2

`${text,,}` is the text in small letters, and `${text//[^a-z0-9]/}` is the text without everything
that isn't a small letter or a digit. `rev` prints each line backwards. Don't forget what is left of
`"?!"`: nothing, and nothing backwards is still nothing.

## Explanation

Clean, turn round, compare:

```sh
text=${1,,}
text=${text//[^a-z0-9]/}
if [ -n "$text" ] && [ "$text" = "$(rev <<< "$text")" ]; then
```

`Never odd or even` becomes `neveroddoreven`, and that is the same in both directions. The order of
the two steps matters: if you remove everything that isn't a small letter first, the `N` is gone
before it can become an `n`.

Two mistakes are common. Removing only the spaces works until somebody writes `Madam, I'm Adam`. And
two empty texts are equal, so without the test `-n` the script calls `?!` a palindrome. Whenever you
compare the results of two commands, ask what happens if both are empty.

`tr` can do the cleaning too. `-d` deletes, and `-c` turns the list into its opposite, so this keeps
only the characters that are listed:

```sh
text=$(printf '%s' "$1" | tr '[:upper:]' '[:lower:]' | tr -dc 'a-z0-9')
```

And without `rev`, a loop compares the first character with the last, the second with the last but
one, and so on to the middle:

```sh
for ((i = 0; i < ${#text} / 2; i++)); do
  [ "${text:i:1}" = "${text: -1 - i:1}" ] || { echo no; exit 1; }
done
```
