---
title: unset
description: Removes a variable, an array element or a function from the shell.
category: Shell built-ins
keywords: [delete variable, remove variable, clear variable, remove function, remove environment variable]
usage: unset [-v] [-f] NAME...
options:
  - flags: ["-v"]
    text: Remove a variable, never a function.
  - flags: ["-f"]
    text: Remove a function, never a variable.
  - flags: ["-n"]
    text: Remove the reference itself (made with declare -n), not the variable it points to.
related: [syntax/variables, syntax/default-values, commands/export, syntax/arrays, commands/alias]
exercises: []
---

## Remove a variable

Give the name without `$`:

```run
discount=10
unset discount
echo "discount: ${discount-not set}"
```

```output
discount: not set
```

An exported variable is gone from the environment too, so programs you start no longer see it. Removing a
variable that doesn't exist isn't an error.

## Not set is not the same as empty

Often you only want to empty a variable. Then assign nothing:

```run
discount=
echo "discount: [${discount-not set}]"
```

```output
discount: []
```

In many places both behave the same: `[[ -z $discount ]]` is true for both. The difference shows with
`set -u`, where using a variable that isn't set is an error and an empty one is fine, and with
`[[ -v discount ]]`, which asks whether it's set.

## Remove one element of an array

Quote it. Otherwise the shell can take `[1]` for a file name pattern:

```run
items=(desk lamp chair)
unset 'items[1]'
echo "${items[@]}"
echo "${!items[@]}"
```

```output
desk chair
0 2
```

The other elements keep their numbers, so there's now a gap at 1. Close it with `items=("${items[@]}")`.
`unset items` removes the whole array.

## Remove a function

```run
greet() { echo "Hello $1"; }
unset -f greet
greet Ada
```

```output
-bash: greet: command not found
```

Without `-f`, `unset NAME` looks for a variable first and only then for a function. An alias is something else
again: remove it with `unalias`.

## For one command only

To run a single command without a variable, `env -u` leaves your shell as it is:

```run
export LANG=C.UTF-8
env -u LANG bash -c 'echo "LANG: ${LANG-not set}"'
```

```output
LANG: not set
```

## Usual mistakes

- **`unset $name`** removes the variable whose *name is in* `name`. Leave out the `$`.
- **In a script or `( … )`, it only counts there.** Your terminal's variable stays.
- **`cannot unset: readonly variable`**: it was made with `readonly` or `declare -r`. It stays until the shell
  ends.
- **`rm -rf "$dir"/*` after `unset dir`** means `rm -rf /*`, which deletes the whole system. Write
  `"${dir:?}"/*`: when `dir` is empty or not set, Bash then prints an error and runs nothing.
