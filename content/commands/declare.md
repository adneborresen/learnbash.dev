---
title: declare
description: Creates variables of a certain kind - lists, lookup tables, constants - and shows what a variable holds.
category: Shell built-ins
keywords: [local, readonly, typeset, associative array, constant, dictionary, integer variable, variable type]
usage: declare [OPTION]... [NAME[=VALUE]]...
options:
  - flags: ["-A"]
    text: Make a lookup table (an associative array), with texts as keys.
  - flags: ["-a"]
    text: Make a list (an array), numbered from 0.
  - flags: ["-r"]
    text: Make the variable read-only, so it can't be changed or removed.
  - flags: ["-i"]
    text: Treat whatever is assigned to the variable as a calculation with whole numbers.
  - flags: ["-x"]
    text: Export the variable to the programs started from this shell.
  - flags: ["-l"]
    text: Turn everything assigned to the variable into lower case.
  - flags: ["-u"]
    text: Turn everything assigned to the variable into upper case.
  - flags: ["-n"]
    text: Make the variable a second name for another variable.
  - flags: ["-g"]
    text: Make the variable global, even inside a function.
  - flags: ["-p"]
    text: Show the variable's kind and value, as a command that would create it.
  - flags: ["-f"]
    text: Show the code of a function.
  - flags: ["-F"]
    text: Show only the names of the functions.
related: [syntax/local-variables, syntax/associative-arrays, syntax/arrays, commands/export, errors/readonly-variable]
exercises: [look-it-up, function-inputs]
setup: |
  cat > vat.sh <<'EOF'
  #!/bin/bash
  add_vat() {
    local price=$1
    echo $((price * 120 / 100))
  }
  price=50
  add_vat 140
  echo "price is still $price"
  EOF
---

Simple variables need no `declare`: `name=Ada` is enough. You need it for a lookup table, and it's useful for
the rest of this page.

## A lookup table

```run
declare -A price
price[desk]=140
price[lamp]=25
echo "A lamp costs ${price[lamp]}"
```

```output
A lamp costs 25
```

Without `declare -A` the keys don't work: Bash makes a normal, numbered list, and both prices land in place 0.

## See what is in a variable

`declare -p` shows the kind, the value and every space in it. This is the best way to look at a variable that
behaves strangely:

```run
name="desk lamp "
items=(pen "note book")
declare -p name items
```

```output
declare -- name="desk lamp "
declare -a items=([0]="pen" [1]="note book")
```

## `local`: variables inside a function

`local` is `declare` for functions: the variable disappears when the function ends, and one with the same name
outside isn't touched.

```run
cat vat.sh
bash vat.sh
```

```output
#!/bin/bash
add_vat() {
  local price=$1
  echo $((price * 120 / 100))
}
price=50
add_vat 140
echo "price is still $price"
168
price is still 50
```

`local` takes the same options, such as `local -a list` or `local -i count`. `declare` in a function makes
local variables as well; add `-g` if you want a global one.

## `readonly`: values that must not change

`readonly NAME=VALUE` and `declare -r NAME=VALUE` protect a variable:

```run
readonly VAT=20
VAT=25
```

```output
-bash: VAT: readonly variable
```

There's no way back within the same shell. A script prints the error, abandons the function or loop it's in,
and goes on with the next line and the old value.

## Numbers, upper and lower case

```run
declare -i total=5
total=total+3
declare -u code=ab-12
echo "$total $code"
```

```output
8 AB-12
```

`-i` surprises whoever reads the script later: `total=abc` silently gives 0. `total=$((total + 3))` shows what
happens.

## Look at a function

```run
greet() { echo "Hello $1"; }
declare -f greet
```

```output
greet () 
{ 
    echo "Hello $1"
}
```

## Usual mistakes

- **`declare: -A: invalid option`** on a Mac: its Bash is version 3.2, from 2007. Lookup tables need version 4.
- **`local file=$(mktemp)` hides failures.** The status is that of `local`. Write `local file` first, then
  `file=$(mktemp)` on its own line. The same goes for `declare`, `readonly` and `export`.
- **`local: can only be used in a function`**: outside, write the assignment alone.
- **`declare -a list=$1`** makes a list with one item. Items go in parentheses: `list=("$@")`.
