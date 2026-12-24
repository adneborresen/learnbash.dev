---
title: "Tests: `[ ]` and `[[ ]]`"
description: The two kinds of square brackets for conditions, how they differ, and which one to use when.
category: Tests and decisions
keywords: [double brackets, single brackets, square brackets, "[[ vs [", condition, test command, if brackets]
related: [syntax/if, syntax/file-tests, syntax/compare-strings, syntax/compare-numbers, commands/test]
exercises: [is-it-there, compare-words, compare-numbers]
setup: |
  mkdir reports
  printf 'desk 140\n' > 'may report.txt'
---

## Which one?

- In a Bash script: `[[ … ]]` for text and files, `(( … ))` for numbers.
- In a script that starts with `#!/bin/sh`, or must run in other shells: `[ … ]`.

```run
file='may report.txt'
if [[ -f $file ]]; then
  echo "found it"
fi
```

```output
found it
```

The brackets print nothing. They answer with their exit status, 0 for yes and 1 for no, which is what
`if`, `while`, `&&` and `||` look at:

```run
[[ -d reports ]]; echo $?
[[ -d invoices ]] || echo "no such folder"
```

```output
0
no such folder
```

## What you can ask

| Condition | True if |
|---|---|
| `[[ -f $path ]]` | it's a file ([more file tests](/syntax/file-tests/)) |
| `[[ -d $path ]]` | it's a folder |
| `[[ $a == "$b" ]]` | the texts are the same ([more on text](/syntax/compare-strings/)) |
| `[[ -z $a ]]` | the text is empty |
| `[[ -n $a ]]` | the text isn't empty |
| `[[ -v name ]]` | the variable `name` is set, even if it's empty |
| `(( a < b ))` | the number is smaller ([more on numbers](/syntax/compare-numbers/)) |

## The difference

`[` is a command. Bash prepares its arguments like those of any other command: it splits variables at
spaces, looks for file names, and takes `>` as a redirection. `[[` is part of Bash's language, so none
of that happens.

```run
[ -f $file ] && echo "[ ] found it"
[ -f "$file" ] && echo "[ ] with quotes found it"
[[ -f $file ]] && echo "[[ ]] found it"
```

```output
-bash: [: may: binary operator expected
[ ] with quotes found it
[[ ]] found it
```

| | `[ … ]` | `[[ … ]]` |
|---|---|---|
| Works in | every shell | Bash, Zsh, Ksh |
| Variables without quotes | break when empty or with spaces | are fine, except [after `==`](/syntax/compare-strings/) |
| "and", "or" inside | no | `&&`, `\|\|` |
| `==` with patterns such as `*.txt` | no | yes |
| Regular expressions with `=~` | no | yes |
| `<` and `>` compare text | only as `\<`, `\>` | yes |

## And, or, not

```run
size=3
[[ -d reports && ! -d invoices ]] && echo "invoices is still missing"
[ -f "$file" ] && [ "$size" -lt 5 ] && echo "small"
```

```output
invoices is still missing
small
```

With `[ ]`, use a separate pair of brackets for each question and join them outside. You may see
`[ a -a b ]` and `[ a -o b ]` in old scripts. They are obsolete and can be misunderstood by the shell.

## Usual mistakes

- **No spaces.** `[` and `[[` are words, so they need a space after them, and one before the closing bracket:

```run
[[-f $file]]
```

```output
-bash: [[-f: command not found
```

- **`[[ $a=$b ]]` is always true.** Without spaces around `=`, it's one piece of text, and that isn't empty.
- **`[ $stock > 5 ]`** is true for every number, and creates a file called `5`. Write `[ "$stock" -gt 5 ]` or
  `(( stock > 5 ))`.
- **`[[: not found`**: the script was started with `sh`. Start it with `bash`, or use `[ ]`.
- **Brackets around a command**: `if [[ grep -q desk "$file" ]]` gives
  [`conditional binary operator expected`](/errors/conditional-binary-operator/). A command is a condition by
  itself: `if grep -q desk "$file"`.
