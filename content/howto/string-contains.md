---
title: How do I check whether a text contains a word?
description: "Find out in Bash whether a string contains another one: exactly, in any spelling, as a whole word, or one of several."
category: Text and variables
keywords: [string contains substring, check if string contains, substring in string, text in variable, contains word, find in string, position of substring, includes]
related: [syntax/compare-strings, syntax/case, syntax/regex-match, commands/grep, howto/is-it-in-the-list]
exercises: [compare-words, choose-a-path]
---

```sh
if [[ $text == *"$word"* ]]; then
  echo "found"
fi
```

A star stands for any characters, also for none. So the condition reads: anything, then the word, then anything.
The stars have to be outside the quotes, and the word inside them, so that it's taken letter by letter.

```run
address="12 Harbour Street, Oslo"
city=Oslo
if [[ $address == *"$city"* ]]; then echo "delivered by bike"; fi
[[ $address == *"$city"* ]] || echo "sent by post"
```

```output
delivered by bike
```

For "doesn't contain", write `!=` instead of `==`.

## Ignore upper and lower case

Compare in small letters. `${address,,}` needs Bash 4, so it doesn't work with the old one on a Mac:

```run
[[ ${address,,} == *"oslo"* ]] && echo "found"
```

```output
found
```

## One of several words

`case` is the clearest way, and also works in `sh`:

```run
case $address in
  *Oslo* | *Bergen*) echo "no customs form" ;;
  *) echo "customs form needed" ;;
esac
```

```output
no customs form
```

## Only as a whole word

`*box*` also fits `mailbox`. `grep -w` looks for whole words, and `-q` keeps it quiet:

```run
note="leave it in the mailbox"
[[ $note == *box* ]] && echo "contains box"
grep -qw box <<< "$note" || echo "but not as a word"
```

```output
contains box
but not as a word
```

## Where is it?

Cut off everything from the word on. The length of the rest is the position, counted from 0:

```run
before=${address%%"$city"*}
echo "${#before}"
```

```output
19
```

## Usual mistakes

- **`[[ $text == "*$word*" ]]`**: in quotes, a star is only a star.
- **`[ "$text" == *lamp* ]`** with single brackets doesn't know such patterns. It compares with the names of files, or
  with the stars themselves.
- **An empty word is always found.** Check first that `$word` [has a value](/howto/check-if-a-variable-is-set/).
- **A loop over the lines of a file** with this test is slow. `grep -F "$word" FILE` does it in one go, and
  `if grep -qF "$word" FILE` only asks.
