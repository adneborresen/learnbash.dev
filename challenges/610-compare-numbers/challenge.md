---
id: compare-numbers
title: Compare numbers
module: first-scripts
concept: "Comparing numbers with (( )) or -gt"
introduces: ["(( ))"]
reuses: ["[[ ]]", "[ ]", if, else, "$1", "sort -nr"]
check: state
edit: [parcel.sh]
---

## Story

Olu's team loads the van. `~/parcel.sh` tells them how many people should lift a parcel: one for up
to 20 kg, two for anything heavier. This morning it sent two people to a box of 9 kg. Then it told
one person to lift a cupboard of 100 kg, and Olu stopped trusting it.

## Goal

Repair `~/parcel.sh` so that it is right for every weight in whole kilograms:

| Command | Prints |
|---|---|
| `./parcel.sh 9` | `9 kg: one person` |
| `./parcel.sh 20` | `20 kg: one person` |
| `./parcel.sh 21` | `21 kg: two people` |
| `./parcel.sh 100` | `100 kg: two people` |

Exactly 20 kg is still for one person. The two sentences in the script are right; the comparison
isn't.

## Hint 1

Read the script with `cat ~/parcel.sh`, and remember what happened when you sorted numbers as text:
9 came after 40. Inside `[[ ]]`, `>` compares the same way, one character at a time.

## Hint 2

You know `$(( … ))`, which puts a result in its place. Without the `$`, `(( … ))` compares numbers and
answers with its exit status, so it can stand after `if`. It knows `<`, `<=`, `>`, `>=`, `==` and
`!=`. The other way is `[ … ]` with letters in place of the signs: `-gt` means "greater than".

## Hint 3

Only one line has to change:

```sh
if (( $1 > 20 )); then
```

or `if [ "$1" -gt 20 ]; then`, which means the same. Then try 9, 20, 21 and 100.

## Explanation

Inside `[[ ]]`, the signs `<` and `>` compare **text**, as in a dictionary. The first character that
differs decides. `9` comes after `2`, so 9 is "more" than 20, and `1` comes before `2`, so 100 is
"less" than 20. All weights from 10 to 99 happen to come out right, so nobody noticed for a while.

For numbers there are two good ways:

| `(( ))` | `[ ]` | Meaning |
|---|---|---|
| `(( a < b ))` | `[ "$a" -lt "$b" ]` | less than |
| `(( a <= b ))` | `[ "$a" -le "$b" ]` | less than or equal |
| `(( a > b ))` | `[ "$a" -gt "$b" ]` | greater than |
| `(( a >= b ))` | `[ "$a" -ge "$b" ]` | greater than or equal |
| `(( a == b ))` | `[ "$a" -eq "$b" ]` | equal |
| `(( a != b ))` | `[ "$a" -ne "$b" ]` | not equal |

In `(( ))` you may leave out the `$` of a variable with a name. Not for `$1`, though: a bare `1` is
simply the number one.

Three mistakes to know, because none of them gives an error message:

- `[ "$1" > 20 ]`: in single brackets, `>` is still the redirection you know. The test is always
  true, and afterwards there is an empty file called `20`.
- `(( n = 20 ))`: a single `=` stores 20 in `n`. Comparing takes `==`.
- `>` instead of `>=`, or the other way round. Always try the limit itself, and the numbers on both
  sides of it: here 20 and 21.

Both ways only know whole numbers; `2.5` gives an error message. So does `08` in `(( ))`, where a zero
in front means a number in base 8, just as in `$(( ))`.
