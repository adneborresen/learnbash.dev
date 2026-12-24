---
id: look-it-up
title: Look it up
module: data-in-bash
concept: "Finding a value by name: associative arrays"
introduces: ["declare -A"]
reuses: [arrays, "$1", "[[ ]]", if, exit, ">&2", quoting]
check: state
edit: [dial.sh]
other_ways:
  all-in-one-table: "All entries in one go. The result of the lookup is saved in `code`, so the script asks the table only once."
---

## Story

Before a large delivery, Stefan phones the customer. `~/dial.sh` should tell him the country code to
dial first. He filled it with four countries, tried `./dial.sh Peru`, saw `+51` and was happy with it.
Since then he has reached three strangers in Lima. The script says `+51` for Norway as well, and even
for countries that don't exist.

## Goal

Repair `~/dial.sh` and add two countries:

| Command | Prints |
|---|---|
| `./dial.sh Norway` | `+47` |
| `./dial.sh Kenya` | `+254` |
| `./dial.sh Japan` | `+81` |
| `./dial.sh Peru` | `+51` |
| `./dial.sh "New Zealand"` | `+64` |
| `./dial.sh "South Africa"` | `+27` |

For any other word, the script prints nothing on the normal output. It reports `No code for Atlantis`,
with the word it was given, on the error output and ends with exit status 1.

## Hint 1

The items of an array are numbered 0, 1, 2 and so on. The script puts words between the square brackets
instead. An ordinary array has no use for words: they all count as 0, so there is only one place, and the
last country wins. You need another kind of array, one that can be searched by name.

## Hint 2

`declare -A codes` makes `codes` an *associative array*: what's between the square brackets may then be
any text. It has to come before the first entry. If there is no entry for a name, `${codes[$name]}` is
empty, and `[[ -z … ]]` can tell.

## Hint 3

Add these to the script, in the right places:

```sh
declare -A codes
codes["New Zealand"]=64

if [[ -z ${codes[$1]} ]]; then
  echo "No code for $1" >&2
  exit 1
fi
```

## Explanation

An **associative array** is a lookup table. It stores a value under a *key*, and the key can be any text:

```sh
declare -A codes
codes[Norway]=47
codes["New Zealand"]=64
echo "+${codes[Norway]}"
```

You can also write it down in one go: `declare -A codes=([Norway]=47 ["New Zealand"]=64)`.

**`declare -A`** is not optional. Without it, Bash makes an ordinary array, and there the brackets contain
a number or a calculation. In a calculation, a word is the name of a variable, and one that isn't set
counts as 0. So `codes[Norway]`, `codes[Kenya]` and `codes[Atlantis]` are all `codes[0]`. There is no error
message, only the same answer to every question. With `-a` instead of `-A` you get the same.

| You write | You get |
|---|---|
| `${codes[$name]}` | the value for this key, or nothing |
| `${#codes[@]}` | the number of entries |
| `"${codes[@]}"` | all values |
| `"${!codes[@]}"` | all keys, for example for a `for` loop |

The entries have no particular order. If you print them, send the output through `sort`.

Keys must match exactly: `kenya` isn't `Kenya`. If people type them, bring them into one form first, such
as `${1,,}` with keys in small letters. An empty key isn't allowed. `./dial.sh ""` gives the error
`bad array subscript`, so test for it if it can happen.

A `case` with six branches would also do the job here. The table is better when it grows, because it can
be filled from a file:

```sh
while IFS=";" read -r country code; do
  codes[$country]=$code
done < ~/country-codes.txt
```

Associative arrays need Bash 4 or later. The old Bash on macOS answers `declare: -A: invalid option`.
