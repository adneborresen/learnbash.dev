---
id: compare-words
title: Compare words
module: first-scripts
concept: "Comparing text with [[ ]]"
introduces: ["[[ ]]"]
reuses: [if, else, "$1", quoted variables, "$( )"]
check: state
edit: [courier.sh]
---

## Story

Couriers collect parcels at the back door, and not everyone who asks for parcels is a courier. So
there is a word of the day in `~/todays-word.txt`. At the loading bay, Amara types what the courier
says: `./courier.sh lantern`. The script reads today's word, but never compares anything. Everyone
gets parcels.

## Goal

Change `~/courier.sh` so that it prints one of these three lines:

| The word that is given | The script prints |
|---|---|
| none, as in `./courier.sh`, or an empty one: `./courier.sh ""` | `Which word?` |
| exactly the word of the day | `Correct. Hand over the parcels.` |
| anything else | `Wrong word.` |

- Exactly means exactly. If the word is `lantern`, then `Lantern`, `lanterns` and `*` are all wrong.
- The word is a different one every day, and sometimes it is two: `green door`.
- Sometimes nobody has filled in `~/todays-word.txt`. Then an empty word still isn't correct.

## Hint 1

There are three cases, so you need `if`, `elif` and `else`. Think about the order: which case has to
be dealt with before you compare anything?

## Hint 2

`[[ … ]]` tests text. `[[ $a == "$b" ]]` succeeds if both are the same, and `[[ -z $a ]]` if `$a` is
empty. The quotes around the right-hand side make Bash compare it letter by letter. Spaces are
needed inside the brackets and around `==`.

## Hint 3

Keep the first two lines of the script. Below them:

```sh
if [[ -z $1 ]]; then
  echo "Which word?"
elif [[ $1 == "$word" ]]; then
```

The `Correct.` line follows, then `else` with `Wrong word.` and `fi`.

## Explanation

**`[[ … ]]`** is Bash's own test. Like `[`, it answers with an exit status, but it is made for text:

| Test | Succeeds if |
|---|---|
| `[[ $a == "$b" ]]` | both are the same text |
| `[[ $a != "$b" ]]` | they are different |
| `[[ -z $a ]]` | `$a` is empty, or was never set |
| `[[ -n $a ]]` | `$a` isn't empty |

The tests for files that you know, such as `-f`, work in it too.

Inside `[[ ]]`, Bash doesn't split variables at spaces, so `$1` needs no quotes there. The
right-hand side of `==` is the exception. Without quotes it is a **pattern**, like the ones for file
names. That is useful if you mean it: `[[ $file == *.jpg ]]`. It is a hole in your door if you
don't. With `[[ $word == $1 ]]`, somebody who says `*` is always right.

The empty word is the other trap. If nobody has filled in the word of the day, "nothing" and
"nothing" are the same text. That's why the script asks about `-z` first. Whenever a script checks a
password or a code, ask yourself what an empty one does.

The spaces around `==` matter too. `[[ $1=="$word" ]]` has no comparison in it, only one long piece
of text. That isn't empty, so the test always succeeds, without any error message.

`[[ ]]` exists in Bash and a few other shells, but not in the simple `sh` of many systems. There you
write `[ "$a" = "$b" ]`, with one `=` and with quotes around both sides.
