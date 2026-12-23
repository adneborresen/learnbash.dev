---
title: "Local variables: `local`"
description: Keep a function's variables inside the function, so that it can't change those of the rest of the script.
category: Loops and functions
keywords: [local variable, global variable, scope, variable in function, function changes variable, declare -g]
related: [syntax/functions, syntax/variables, commands/declare, syntax/subshell, syntax/strict-mode]
exercises: [function-inputs]
---

## Without `local`, everything is shared

A variable set in a function is the same one as outside:

```run
file=orders.csv
check() {
  file=$1.bak
  echo "checking $file"
}
check prices
echo "now working on $file"
```

```output
checking prices.bak
now working on prices.bak
```

The function has changed `file` for everybody. `local` gives it a variable of its own:

```run
check() {
  local file=$1.bak
  echo "checking $file"
}
file=orders.csv
check prices
echo "now working on $file"
```

```output
checking prices.bak
now working on orders.csv
```

When the function ends, its `file` is gone and the outer one is untouched. Make it a habit: every variable that
only the function needs is declared with `local`, at the top.

## The easy one to miss: loop variables

```run
count_up() { for (( i = 1; i <= 3; i++ )); do :; done; }
for i in 1 2; do count_up; echo "round $i"; done
```

```output
round 4
round 4
```

`count_up` uses the same `i` as the loop that calls it. `local i` at its start fixes that.

## Several at once, arrays, constants

```sh
local product=$1 amount=$2     # several in one line
local line                     # no value yet
local -a files=(*.txt)         # an array
local -A price=([lamp]=25)     # an array with names as keys
local -i total=0               # only whole numbers
local -r limit=10              # can't be changed
```

## Take the result of a command

`local` is a command and has an exit status of its own, which hides that of the command inside `$( )`:

```run
first() { local text=$(cat missing.txt); echo "status: $?"; }
second() { local text; text=$(cat missing.txt); echo "status: $?"; }
first
second
```

```output
cat: missing.txt: No such file or directory
status: 0
cat: missing.txt: No such file or directory
status: 1
```

So use two steps, as in `second`, when you want to know whether the command worked. `set -e` doesn't notice the
failure in `first` either.

## What functions called from there see

A local variable also exists in the functions that its function calls:

```run
show() { echo "size: $size"; }
outer() { local size=large; show; }
size=small
outer
show
```

```output
size: large
size: small
```

It's clearer to pass such values as arguments.

## Usual mistakes

- **`local` outside a function** gives `local: can only be used in a function`.
- **`local file = orders.csv`** gives ``local: `=': not a valid identifier``. As in every assignment, there are no
  spaces around `=`.
- **`declare` in a function** makes local variables too. To set a global one, write `declare -g name=value`.
- **No `local` because "the function is short".** Names such as `i`, `file` and `line` are used everywhere in a
  script, and the mistakes are hard to find.
