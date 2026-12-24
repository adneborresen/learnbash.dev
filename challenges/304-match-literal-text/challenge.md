---
id: match-literal-text
title: "Exactly that text"
module: clean-export
concept: "Searching for text exactly as written with grep -F"
introduces: ["grep -F"]
reuses: [grep, wc, "|", quoting, "~"]
check: answer
answer_label: "Orders for PA-1.5"
expected_answer: "17"
---

## Story

The power adapter `PA-1.5` can overheat, and its maker is calling it back. Mireille from customer
service has to write to everyone who bought one. She wants to know how many letters to print.

## Goal

`~/adapters.txt` has one order per line: `order;model;quantity`. Count the orders for the model
`PA-1.5` and enter the number.

Other models have similar names, such as `PA-125`. They are fine and must not be counted, so look
at the lines you find before you trust a number.

## Hint 1

Search for the model and read what comes back. Are there other models in the output? To `grep`, the
text you search for is a pattern, and some characters in a pattern have a special meaning.

## Hint 2

In a pattern, a dot stands for any single character. That's why `PA-1.5` also finds `PA-125`.
`grep -F TEXT FILE` (F for "fixed text") gives no character a special meaning: a dot is just a dot.

## Hint 3

Run `grep -F "PA-1.5" ~/adapters.txt` and check that only the right model is left. Then count the
lines: `grep -F "PA-1.5" ~/adapters.txt | wc -l`.

## Explanation

`grep` searches for a **pattern**, a small language for describing text. Letters and digits mean
themselves, but a few characters don't:

| In a pattern | Means |
|---|---|
| `.` | any single character |
| `*` | the character before it, any number of times, or not at all |
| `[` | the start of a set of characters |
| `\` | makes the special character after it ordinary: `\.` is just a dot |

So `grep "PA-1.5"` finds `PA-1.5`, but also `PA-125` and `PA-165`. It doesn't complain, it simply
finds more than you meant. **`grep -F`** switches the pattern language off and looks for the text
exactly as you wrote it.

Quotes don't help here. They are for Bash: they keep the text together until it reaches `grep`.
What the dot means is decided afterwards, by `grep` itself. The two protect against different
things, and you often want both.

Note that `*` means something else here than in file names. For Bash, `*.txt` is "anything, then
.txt". For `grep`, `5*` is "any number of fives, even none", which is found on every line.

With only one dot to protect, the backslash works as well: `grep "PA-1\.5"`. Use `-F` whenever you
search for text that isn't meant as a pattern: prices, version numbers, file names, web addresses.

`-F` still finds the text anywhere in a line. `grep -F "PA-1.5"` would also find a model called
`PA-1.50`. The next challenge shows how to say where the text must be.
