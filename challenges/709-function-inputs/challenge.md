---
id: function-inputs
title: What a function knows
module: loops-functions
concept: "A function's own arguments and its own variables"
introduces: [local]
reuses: [functions, "$1", for, "$@", "$( )", "$(( ))", quoted variables]
check: state
edit: [picking-list.sh]
---

## Story

Before Ximena walks through the warehouse, she prints a picking list: which shelf to go to for each
product, step by step. Her script looks up the shelf in `~/shelves.txt`. She has just moved that part
into a function, `show_shelf`, and now nothing is right any more:

```
$ ./picking-list.sh mug teapot
Step 1
: shelf 
Step 1
: shelf 
```

## Goal

Repair `~/picking-list.sh`, so that it prints this again:

```
$ ./picking-list.sh mug teapot "tea set"
Step 1
mug: shelf 14
Step 2
teapot: shelf 3
Step 3
tea set: shelf 27
```

There are two mistakes. Both are about what the function gets from the rest of the script, and what it
changes there. Repair one and run the script again before you look for the other.

- It must work for any number of products, also with spaces in their names.
- `show_shelf` prints the line for the one product that it's given.
- `show_shelf` may use a variable for itself, but after a call, nothing outside the function has
  changed: no variable has another value, and there isn't a new one.

## Hint 1

Read the script. The function asks for `$1`. The script has a `$1` as well, the first product. But a
function is called like a command. Which arguments does it get in the line that uses it?

When the shelves are right, look at the steps. Where might `Step 15` come from?

## Hint 2

Inside a function, `$1` is the first argument of the *function*. You give it one when you use it, as
with any command: `greet "Ada Lovelace"`.

Variables are different: the script and the function share them. Here, both store something in
`number`. `local number` as the first line of a function gives it a variable of its own, which
disappears when the function ends.

## Hint 3

In the loop:

```sh
  show_shelf "$product"
```

And at the beginning of the function:

```sh
show_shelf() {
  local number
  …
```

## Explanation

A function has its own **arguments**, but it shares the **variables** of the script.

**Arguments.** Inside a function, `$1`, `$2`, `"$@"` and `$#` belong to the function. It gets what
stands behind its name where it's used, and it doesn't see the arguments of the script. When the
function ends, the script's `$1` is back.

```sh
show_shelf "$product"     # in show_shelf, $1 is the product
show_shelf                # in show_shelf, $1 is empty
```

**Variables.** A variable that a function sets is the same one everywhere in the script. Here,
`number` was the step in one place and the shelf in the other:

| | `number` in the script |
|---|---|
| before `show_shelf mug` | 1 |
| `show_shelf` looks up the shelf | 14 |
| the script adds 1 for the next step | 15 |

**`local number`** makes a second variable with the same name. It exists only until the function
ends, and then the old one is back, unchanged. You could also choose another name. But in a long
script nobody knows all the names, and next month someone uses that one, too. So make it a habit:
declare **every** variable of a function `local`. A loop in a function needs it as well, for example
`local file` before `for file in …`.

Good to know:

- You can give it a value right away: `local name=$1`. With `$( )`, two lines are better, because
  `local number=$(…)` hides whether the command failed.
- `local` only works inside functions. Elsewhere Bash says
  `local: can only be used in a function`.
- In Bash, a function can still *read* the variables of the script that it doesn't declare itself. In
  a small script that's handy for settings. For everything else, arguments are clearer: you see in
  the call what the function works with.

Why does the function change the caller's variable, but a script never does? A script that you start
with `./` runs in a shell of its own. A function runs in the shell that uses it.
