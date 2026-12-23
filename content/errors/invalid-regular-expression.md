---
title: "grep: Unmatched [, [^, [:, [., or [="
description: "A pattern for grep, sed or awk is incomplete: a [ or ( without its partner. For plain text use grep -F, otherwise put a backslash in front."
category: Running commands
keywords: ["grep: Invalid regular expression", "Unmatched ( or \\(", "Unmatched ) or \\)", "Invalid range end", "Trailing backslash", "Invalid back reference", "character class syntax is", "Invalid character class name", "brackets ([ ]) not balanced", "parentheses not balanced", "repetition-operator operand invalid", "grep square bracket"]
related: [commands/grep, guides/regular-expressions, guides/wildcards-and-regular-expressions, commands/sed, errors/sed-unknown-option, syntax/regex-match]
exercises: [any-digit, match-one-character]
setup: |
  printf '%s\n' 'shelf[12] lamps' 'shelf[7] chairs (old)' 'path C:\shop\' > stock.txt
---

## What it means

`grep` doesn't look for text, but for a pattern, in which some characters have a meaning. `[` begins a list of characters, and here
the `]` that ends it is missing:

```run
grep 'shelf[1' stock.txt
```

```output
grep: Unmatched [, [^, [:, [., or [=
```

If the pattern is only a `[`, you see `grep: Invalid regular expression` instead.

## You want to find exactly this text

Then say so with `-F` ("fixed"). No character has a meaning any more:

```run
grep -F 'shelf[1' stock.txt
grep -F '(old)' stock.txt
```

```output
shelf[12] lamps
shelf[7] chairs (old)
```

This is the best answer whenever the text comes from a variable or from somebody else:

```run
wanted='C:\shop\'
grep "$wanted" stock.txt
grep -F "$wanted" stock.txt
```

```output
grep: Trailing backslash
path C:\shop\
```

## You want a pattern, with a real bracket in it

Put a backslash in front of the character that shouldn't have a meaning:

```run
grep 'shelf\[1[0-9]\]' stock.txt
```

```output
shelf[12] lamps
```

## Which message, which mistake

| Message | What's wrong | Example |
|---|---|---|
| `Unmatched [, …` | `[` without `]` | `shelf[1` |
| `Unmatched ( or \(` | a group isn't closed | `grep -E '(old'` |
| `Unmatched ) or \)` | a group was never opened | `sed 's/(a\)/x/'` |
| `Unmatched \{` | `\{` without `\}` | `grep 'a\{3'` |
| `Invalid range end` | a range runs backwards | `[z-a]`, `[a-Z]`, `[0-9-+]` |
| `Trailing backslash` | nothing follows the last `\` | `C:\shop\` |
| `character class syntax is [[:space:]], not [:space:]` | a second pair of brackets is missing | `[:digit:]` |
| `Invalid character class name` | there is no such class | `[[:number:]]`; it's `[[:digit:]]` |
| `Invalid back reference` | `\2` without a second group | `\(a\)\2` |

`grep -P` has words of its own, such as `missing closing parenthesis`. On a Mac, the messages are `brackets ([ ]) not balanced`,
`parentheses not balanced`, `invalid character range` and `repetition-operator operand invalid`; the last one is for a `*` with nothing
in front of it.

## The parentheses are the other way round

`grep` and `sed` have two ways to write a pattern, and `(` is where they differ:

| | A real parenthesis | A group |
|---|---|---|
| `grep`, `sed` | `(` | `\(` … `\)` |
| `grep -E`, `sed -E`, `awk`, `[[ =~ ]]` | `\(` | `(` … `)` |

So `grep '(old'` works, and with `-E` the same pattern is a mistake:

```run
grep '(old' stock.txt
grep -E '(old' stock.txt
grep -E '\(old' stock.txt
```

```output
shelf[7] chairs (old)
grep: Unmatched ( or \(
shelf[7] chairs (old)
```

## A minus sign in brackets

Between two characters, `-` means "from … to". `[0-9-+]` looks like a range from `9` to `+`. Put a real minus sign last:

```run
grep -c '[0-9+-]' stock.txt
```

```output
2
```

And `[a-Z]` can't work, because `Z` comes before `a`. Write `[a-zA-Z]`, or `[[:alpha:]]`, which includes letters such as `é`.

## Usual mistakes

- **No quotes.** Without them, the shell takes the backslashes away before `grep` sees them, and may put in file names for `[…]`. Always
  write the pattern in single quotes.
- **No message in `[[ $text =~ $pattern ]]`.** With a broken pattern, the test only ends with status 2, and that looks like "no match".
  Newer versions of Bash say something. Try the pattern with `grep -E` first.
- **`stray \ before …`** is only a warning of newer versions: the backslash in front of this character has no meaning. Mostly you wrote `\d`, which
  only `grep -P` knows. Use `[0-9]`.

The [tester for patterns](/regex/) shows what a pattern finds while you type.
