---
title: "If and else: `if … then … fi`"
description: Runs commands only when a condition is true, with elif and else for the other cases.
category: Tests and decisions
keywords: [bash if else, if then else, else if, condition, if statement, one line if, if not, elif]
related: [syntax/test, syntax/file-tests, syntax/compare-strings, syntax/compare-numbers, syntax/case]
exercises: [only-if, otherwise, release-check, fizzbuzz]
setup: |
  printf 'desk\nlamp\nsofa\n' > products.txt
---

## A complete example

```run
stock=4

if (( stock == 0 )); then
  echo "sold out"
elif (( stock < 10 )); then
  echo "only $stock left"
else
  echo "in stock"
fi
```

```output
only 4 left
```

The conditions are tried from top to bottom, and only the first one that's true counts. `elif` and
`else` can be left out, and there can be any number of `elif` parts. `fi` ends it.

## What goes after `if`

| To check | Write | More |
|---|---|---|
| numbers | `if (( stock < 10 ))` | [Compare numbers](/syntax/compare-numbers/) |
| text | `if [[ $status == open ]]` | [Compare text](/syntax/compare-strings/) |
| a file | `if [[ -f orders.csv ]]` | [File tests](/syntax/file-tests/) |
| whether a command works | `if grep -q lamp products.txt` | below |

The last row is the general rule: after `if` comes a **command**. `if` runs it and looks at its exit
status. 0 means yes, anything else means no. `(( ))` and `[[ ]]` give such a status too, so they need no
special treatment.

```run
if grep -q lamp products.txt; then
  echo "we sell lamps"
fi
```

```output
we sell lamps
```

No brackets here: `grep` itself is the condition. In older scripts, and in scripts for `sh`, you see single
brackets, as in `if [ -f orders.csv ]`. [Tests](/syntax/test/) explains the difference.

## If not

An exclamation mark with a space after it turns the answer round:

```run
if ! grep -q chair products.txt; then
  echo "no chairs"
fi
```

```output
no chairs
```

Every failure counts here, so `no chairs` would also be printed if `products.txt` didn't exist.

## Two conditions at once

`&&` means "and", `||` means "or":

```run
stock=4
if [[ -f products.txt ]] && (( stock > 0 )); then
  echo "ready to sell"
fi
```

```output
ready to sell
```

Inside `[[ ]]` and `(( ))` they work as well: `if (( stock > 0 && stock < 10 ))`.

## On one line

Put a semicolon where a command ends. There is none directly after `then` and `else`:

```run
if (( stock > 0 )); then echo "yes"; else echo "no"; fi
```

```output
yes
```

For a single command without `else`, `(( stock > 0 )) && echo "yes"` is shorter.

## Usual mistakes

- **``syntax error near unexpected token `fi'``**: often the `;` before `then` is missing. In
  `if [ -f a.txt ] then`, the word `then` is just one more argument of `[`. It's also the message for a branch
  with nothing in it. Put `:` there, a command that does nothing.
- **The prompt changes to `>`.** Bash waits for the rest, up to `fi`. Type it, or press Ctrl+C.
- **[`syntax error: unexpected end of file`](/errors/unexpected-end-of-file/)** in a script: a `fi` is missing.
- **`else if` instead of `elif`** starts a second `if` inside the first, which needs a `fi` of its own.
- **`if [$stock -eq 0]`** gives `[4: command not found`. `[` needs a space after it and one before `]`.
- **`if [ grep -q lamp products.txt ]`** compares words instead of running `grep`, and gives an error from `[`.
  Leave out the brackets when the condition is a command.
