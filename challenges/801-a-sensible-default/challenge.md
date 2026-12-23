---
id: a-sensible-default
title: A sensible default
module: data-in-bash
concept: "A value to use when none is given"
introduces: ["${ :-}"]
reuses: ["$1", variables, quoted variables, "[[ ]]"]
check: state
edit: [reserve.sh]
other_ways:
  directly-in-the-text: "The defaults can stand in the middle of the text. That's short, and good enough when each value is used only once."
---

## Story

Customers phone and ask the shop to put something aside for them. Hana does that with
`~/reserve.sh`. She types the product, how many pieces, and for how many days. Nearly always it is one
piece for seven days. When she leaves those two numbers out, the slip on the shelf says
`Reserved:  x lamp, for  days`.

## Goal

Change `~/reserve.sh` so that the number of pieces and the number of days can be left out:

| Command | Prints |
|---|---|
| `./reserve.sh lamp 2 14` | `Reserved: 2 x lamp, for 14 days` |
| `./reserve.sh lamp 2` | `Reserved: 2 x lamp, for 7 days` |
| `./reserve.sh lamp` | `Reserved: 1 x lamp, for 7 days` |
| `./reserve.sh lamp "" 14` | `Reserved: 1 x lamp, for 14 days` |

As the last line shows, an empty word counts as left out. That way, Hana can choose the days without
having to think about the pieces.

## Hint 1

An argument that isn't given is simply empty. You could test both with `[[ -z … ]]`, one `if` for
each. Bash can also say "this value, or else that one" in the place where the value is used.

## Hint 2

You know `$name` and `${name}`. Inside the braces you can add what to do when there is no value:
`${name:-text}` is the value of `name`, or `text` if `name` is empty or was never set. It works for
`$1`, `$2` and `$3` too.

## Hint 3

Change the two lines in the middle of the script. The first becomes:

```sh
pieces=${2:-1}
```

The one for the days works the same way, with `3` for the argument and `7` for the default. Then try
all four commands from the goal.

## Explanation

**`${name:-text}`** gives you the value of a variable, or the text after `:-` if there is no value.
That text is called a **default**.

```sh
pieces=${2:-1}
days=${3:-7}
```

| Call | `${2:-1}` |
|---|---|
| `./reserve.sh lamp 2` | `2` |
| `./reserve.sh lamp` | `1` |
| `./reserve.sh lamp ""` | `1` |

The form without the colon, `${2-1}`, uses the default only if the argument is missing altogether. An
empty one stays empty. The colon is nearly always what you want.

`$2` itself doesn't change. Further down in the script, `$2` is still empty, so save the result in a
variable, as above, and use that from then on.

The default can be anything that makes a value, such as another variable or a command:

```sh
folder=${1:-$HOME}
name=${2:-$(cat ~/name.txt)}
```

It is also a good way to read a setting from outside. With `shop=${SHOP:-main}`, a branch can `export`
its own `SHOP`, and everybody else needs to do nothing.

Watch the small signs:

- `${2:1}`, without the `-`, means something else: the value of `$2` without its first character. There
  is no error message, only a strange result.
- `$2:-1`, without the braces, is the value of `$2` followed by the text `:-1`.
- `${2 :-1}`, with a space, gives `bad substitution`.

Choose defaults that do no harm. One piece for seven days is a good one. For a script that deletes
things, it is better to stop and ask than to guess a folder.
