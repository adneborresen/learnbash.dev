---
id: a-name-that-isnt-set
title: A name that isn't set
module: robust-scripts
concept: "set -u: stop at a variable that was never set"
introduces: ["set -u"]
reuses: [variables, quoted variables, "$1", "$?", rm, "set -e"]
check: state
edit: [forget.sh]
---

## Story

Customers can ask the shop to forget them. Then someone runs `~/forget.sh` with the name of the
customer, and the script deletes the customer's folder in `~/customers`. This morning Takeda Design
asked. The script printed `Forgotten: takeda`, and it was true. It had also forgotten everybody else.

## Goal

The script deletes with `rm -rf`, which removes a folder with everything in it and never asks. So it
has to be sure what it deletes. Change `~/forget.sh`:

- **With a name**, such as `./forget.sh takeda`, it deletes that customer's folder and no other, and
  prints `Forgotten: takeda`. Names can contain spaces.
- **Without a name** it deletes nothing, doesn't print `Forgotten:`, and ends with an exit status
  other than 0.

There is a mistake in the script that is easy to overlook. Before you search for it with your eyes, let
Bash find it.

Your machine has a copy of the customers. If they are gone, press **Reset**.

## Hint 1

For Bash, a variable that nobody has set is no mistake. It is simply empty. What does the path
`~/customers/"$name"` look like if the name is empty? There is a setting that makes Bash treat this as
an error. It works like `set -e`, with another letter.

## Hint 2

The setting is `set -u`, and it belongs above the first line that uses a variable. With it, Bash stops at
a variable that was never set, and names it. Run `./forget.sh takeda` again and read the message
carefully, letter by letter.

## Hint 3

Write `set -u` below the comment. The message is `costumer: unbound variable`: in the line with `rm`,
two letters of `customer` have changed places. Correct them:

```sh
rm -rf ~/customers/"$customer"
```

Then try it with and without a name.

## Explanation

Bash fills in an unknown variable with nothing, without a word. So a slip of two letters turned

```sh
rm -rf ~/customers/"$costumer"
```

into `rm -rf ~/customers/`, which is every customer. Without an argument, the same happens to `$1`.

**`set -u`** makes Bash stop at such a variable ("unbound" means "not set") before it runs the command:

```
./forget.sh: line 5: costumer: unbound variable
./forget.sh: line 4: $1: unbound variable
```

The first message is a typing mistake in the script, the second an argument that wasn't given. One
setting catches both.

It has a limit that matters here. **Set but empty is fine for `set -u`:**

| | `$name` becomes | With `set -u` |
|---|---|---|
| `name` was never set | nothing | the script stops |
| `name=""`, or `./forget.sh ""` | nothing | the script goes on |
| `name=$(…)`, and the command printed nothing | nothing | the script goes on |

So `./forget.sh ""` still deletes every customer. For a line as dangerous as this one, there is a
stricter way to write the variable. `:?` stops the
script if the variable is not set or empty:

```sh
rm -rf ~/customers/"${customer:?}"
```

This accident is a famous one. In 2015, the start script of a games shop's Linux program contained
`rm -rf "$STEAMROOT/"*`. For some people `STEAMROOT` was empty, and the script set about deleting every
file they owned. It was set, but to nothing, so `set -u` would not have saved them. `:?` would.

If a variable may be missing, say so with a default, and `set -u` is content: `${2:-standard}`.
