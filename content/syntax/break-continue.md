---
title: "Break and continue: `break`, `continue`"
description: Leave a loop early with break, or skip the rest of one round with continue.
category: Loops and functions
keywords: [exit loop, stop loop, skip iteration, next iteration, leave a for loop, break out of nested loops]
related: [syntax/for-loop, syntax/while-loop, syntax/if, commands/exit]
exercises: [skip-and-stop, until-it-works]
setup: |
  printf 'desk 0\nlamp 12\nsofa 3\n' > stock.txt
---

## Skip one round: `continue`

`continue` goes straight to the next round. What stands below it in the loop is left out this time.

```run
for file in report.txt photo.jpg notes.txt; do
  if [[ $file != *.txt ]]; then
    continue
  fi
  echo "reading $file"
done
```

```output
reading report.txt
reading notes.txt
```

It keeps loops flat: sort out at the top what doesn't interest you, and the real work follows without another
`if` around it.

## Stop the loop: `break`

`break` ends the loop. The script goes on after `done`.

```run
while read -r product stock; do
  if (( stock > 0 )); then
    echo "first one in stock: $product"
    break
  fi
done < stock.txt
```

```output
first one in stock: lamp
```

`sofa` was never read.

## In short

Both are commands, so they work after `&&` and `||`:

```run
for n in 4 0 7 -1 9; do
  (( n == 0 )) && continue
  (( n < 0 )) && break
  echo "$n"
done
```

```output
4
7
```

## Did the loop find something?

Nothing tells you afterwards whether a loop ended with `break` or by itself. Remember it in a variable:

```run
found=no
while read -r product stock; do
  if [[ $product == sofa ]]; then found=yes; break; fi
done < stock.txt
echo "found: $found"
```

```output
found: yes
```

## A loop inside a loop

They apply to the innermost loop. A number says how many loops to leave:

```run
for shelf in A B C; do
  for place in 1 2 3; do
    echo "looking at $shelf$place"
    [[ $shelf$place == B1 ]] && break 2
  done
done
```

```output
looking at A1
looking at A2
looking at A3
looking at B1
```

`continue 2` goes on with the next round of the outer loop.

## Usual mistakes

- **`exit` instead of `break`** ends the whole script. At the prompt it closes the terminal.
- **`break` in a `case`** isn't needed, as it is in other languages: `;;` ends the branch. Inside a loop, `break`
  leaves the loop, not the `case`.
- **Outside a loop**, Bash prints ``break: only meaningful in a `for', `while', or `until' loop`` and goes on.
- **`continue` before the counter is raised.** In a `while` loop, the condition then never changes, and the loop
  runs for ever. Raise the counter first, or use a `for` loop.
