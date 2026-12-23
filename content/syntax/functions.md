---
title: "Functions: `name() { …; }`"
description: Give several commands a name, pass them arguments, and use what they print or whether they worked.
category: Loops and functions
keywords: [define function, bash function, function arguments, return value, call function, reuse code, subroutine, "can only return from a function or sourced script", recursion, recursive function]
related: [syntax/local-variables, syntax/positional-parameters, syntax/exit-status, commands/source, commands/alias, guides/classic-exercises]
exercises: [name-a-task, function-inputs, function-answers, retry, tic-tac-toe]
setup: |
  printf 'desk;140\nlamp;25\n' > prices.csv
---

## A complete example

```run
greet() {
  echo "Hello, $1"
}

greet Ada
greet "Grace Hopper"
```

```output
Hello, Ada
Hello, Grace Hopper
```

`name() { … }` defines the function and runs nothing yet. From then on, its name is a command. You call it like
any other command, without brackets.

`function greet { … }` is another spelling of the same, which not every `sh` knows.

## Arguments

Inside the function, `$1`, `$2` and so on are the function's own arguments, not those of the script. `$#` is
their number, and `"$@"` all of them:

```run
order() {
  local product=$1 amount=${2:-1}
  echo "$amount x $product"
}
order lamp 3
order desk
```

```output
3 x lamp
1 x desk
```

`${2:-1}` uses 1 when there's no second argument. `local` keeps the variables inside the function, see
[Local variables](/syntax/local-variables/).

## Give back a text or a number

A function has no return value as in other languages. It prints its result, and the caller takes it with
`$( )`:

```run
price_of() {
  grep "^$1;" prices.csv | cut -d ';' -f 2
}
price=$(price_of lamp)
echo "two lamps cost $(( price * 2 ))"
```

```output
two lamps cost 50
```

## Answer yes or no

`return` ends the function and sets its exit status: 0 for yes or "it worked", 1 to 255 for no. Then `if`, `&&`
and `||` can use it:

```run
is_number() {
  [[ $1 =~ ^[0-9]+$ ]]
}
is_number 42 && echo "42 is a number"
is_number lots || echo "lots isn't"
```

```output
42 is a number
lots isn't
```

There's no `return` here because none is needed: without it, the status is that of the last command. Use it to
leave early:

```run
backup() {
  if [[ ! -f $1 ]]; then
    echo "backup: no such file: $1" >&2
    return 1
  fi
  cp "$1" "$1.bak"
}
backup orders.csv || echo "no backup made"
```

```output
backup: no such file: orders.csv
no backup made
```

## In a script

A function must be defined before the line that calls it runs. The usual order is: settings, functions, and the
work at the end. In longer scripts, that work is a function too, called on the last line:

```sh
#!/bin/bash

log() { echo "$(date +%T) $*" >&2; }

main() {
  log "starting"
  …
}

main "$@"
```

Functions you want at every prompt go into `~/.bashrc`. For a file with functions that several scripts share,
load it with [`source`](/commands/source/).

## A function that calls itself

That's called recursion. It fits things that contain others of their kind, such as folders in folders. Each call works on
a smaller part, and one that finds nothing more to do ends it:

```run
mkdir -p shop/orders/2026 shop/photos
show_tree() {
  local folder=$1 indent=$2 entry
  for entry in "$folder"/*/; do
    [[ -d $entry ]] || continue
    echo "$indent$(basename "$entry")"
    show_tree "${entry%/}" "$indent  "
  done
}
show_tree shop ""
```

```output
orders
  2026
photos
```

`local` is needed here. Without it, all calls would share one `entry` and one `indent`, and the inner call would overwrite them. For
folders, [`find`](/commands/find/) does this work already, and it's much faster.

## Look at a function, or remove it

```run
declare -f greet
unset -f greet
greet Ada
```

```output
greet () 
{ 
    echo "Hello, $1"
}
-bash: greet: command not found
```

`declare -F` lists the names of all functions.

## Usual mistakes

- **`greet(Ada)`** is a syntax error. Write `greet Ada`.
- **`return` for a result.** `return "some text"` gives `numeric argument required`, and `return 300` arrives as 44,
  because an exit status only goes up to 255. Print the result instead.
- **`` return: can only `return' from a function or sourced script ``.** This `return` isn't in a function. To end a
  script, use `exit`.
- **`{echo hi;}`**: `{` needs a space after it, and on one line, the last command needs a `;` before `}`.
- **`exit` in a function** ends the whole script. Use `return`.
- **Messages end up in the result.** Everything the function prints goes into `$( )`. Send messages for people
  to the error output with `>&2`.
- **A function with the name of a command**, such as `ls`, hides it. Inside it, `command ls` calls the real one;
  a plain `ls` would call the function again, without end.
