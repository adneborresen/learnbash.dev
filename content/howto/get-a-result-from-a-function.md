---
title: How do I get a result back from a function?
description: "Return a text, a number or two values from a Bash function, and find out whether the function worked."
category: Text and variables
keywords: [return value from function, return string, function output to variable, return number, multiple return values, numeric argument required, return array, printf -v]
related: [syntax/functions, syntax/command-substitution, syntax/local-variables, syntax/exit-status, howto/give-a-list-to-a-function]
exercises: [function-answers]
setup: |
  printf 'desk;140\nlamp;25\n' > prices.csv
---

```run
with_tax() {
  local price=$1
  echo "$(( price * 125 / 100 ))"
}
total=$(with_tax 80)
echo "$total euros"
```

```output
100 euros
```

The function prints its result, and `$( )` around the call catches it. `return` is for something else: it only sets the
exit status, a number from 0 to 255 that says whether the function worked.

## Did it work?

The two go together. The text comes through `$( )`, and `if` looks at the status:

```run
price_of() {
  local line
  line=$(grep "^$1;" prices.csv) || return 1
  echo "${line#*;}"
}
for item in lamp sofa; do
  if price=$(price_of "$item"); then
    echo "$item costs $price"
  else
    echo "no price for $item"
  fi
done
```

```output
lamp costs 25
no price for sofa
```

For a plain yes or no, the status alone is enough: `if is_open; then …`.

## Two results

Print them on one line, and let `read` take them apart:

```run
pack() { echo "$(( $1 / 12 )) $(( $1 % 12 ))"; }
read -r boxes rest <<< "$(pack 40)"
echo "$boxes boxes of 12, and $rest left over"
```

```output
3 boxes of 12, and 4 left over
```

If the results are texts with spaces, print a separator such as `;` between them and write `IFS=';' read …`. For a
whole list, see [lists and functions](/howto/give-a-list-to-a-function/).

## The function also has to remember something

`$( )` runs the function in a copy of the shell. What it changes there is lost. If it keeps a counter, for example, let
it write the result into a variable that you name in the call:

```run
next_order() {
  counter=$(( counter + 1 ))
  printf -v "$1" 'order-%04d' "$counter"
}
counter=41
next_order id
echo "$id, the counter is at $counter"
```

```output
order-0042, the counter is at 42
```

This is also faster, which only matters when a loop calls the function thousands of times.

## Usual mistakes

- **`return "some text"`** gives `numeric argument required`, and `return 300` arrives as 44.
- **Messages in the result.** Everything the function prints goes into the variable. Send messages for people to the
  error output: `echo "looking up $1" >&2`.
- **`local price=$(price_of sofa)`** hides the failure, because the status is then that of `local`. Write `local price`
  on a line of its own first.
- **`exit` inside `$( )`** only ends the copy of the shell, not the script.
