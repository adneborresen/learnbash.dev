---
id: once-for-each
title: Once for each
module: loops-functions
concept: "Repeating commands for every word in a list"
introduces: [for]
reuses: ["$@", "$1", quoted variables, cp, echo, "#!"]
check: state
edit: [post.sh]
---

## Story

Every branch of the shop has a folder in `~/branches`. When there is news, Salma writes it into
`~/notice.txt` and runs `./post.sh lyon` to give Lyon a copy. Today the news is for three branches,
so she typed `./post.sh lyon porto leeds`. Only Lyon got it.

`cp` alone doesn't help. It can put many files into one folder, but not one file into many folders.

## Goal

Change `~/post.sh` so that it takes as many branches as you give it:

```
$ ./post.sh lyon porto leeds
Posted: lyon
Posted: porto
Posted: leeds
```

For every branch it was given, in the same order, the script

- copies `~/notice.txt` into the folder of that branch, such as `~/branches/lyon`
- prints `Posted: ` and the name of the branch

Branches that weren't given get nothing. A name can contain a space: `./post.sh "the hague" cork`.

## Hint 1

The two commands in the script are right, but they run only once. They have to run again for each
name, with another name every time. You already know what stands for all the names together.

## Hint 2

`for` goes through a list of words. It puts the first word into a variable, runs everything between
`do` and `done`, then does the same with the next word. Try it at the prompt:

```sh
for town in oslo turin; do
  echo "Town: $town"
done
```

(After the first line, the prompt becomes `>`. Bash is waiting for `done`.) In the script, the list
is `"$@"` instead of `oslo turin`.

## Hint 3

The loop goes around the two commands that are there:

```sh
for branch in "$@"; do
  …
  echo "Posted: $branch"
done
```

In the `cp` line, too, `"$1"` becomes `"$branch"`.

## Explanation

**`for`** repeats commands, once for each word in a list:

```sh
for branch in lyon porto leeds; do
  echo "Posted: $branch"
done
```

Bash puts `lyon` into the variable `branch` and runs the commands between **`do`** and **`done`**.
Then it puts `porto` into the same variable and runs them again, and so on. You choose the name of
the variable. With an empty list, the commands don't run at all.

The list ends at the `;` or at the end of the line. It can be anything that becomes several words:
names you type, `"$@"`, or `{1..5}`.

What goes wrong most often:

| You write | What happens |
|---|---|
| `for $branch in …` | `` `$branch': not a valid identifier ``. You're naming the variable here, not asking for its value, so there is no `$`. |
| `for branch in "lyon porto leeds"` | One round, with all three names as a single word. `"$*"` does the same. |
| `for branch in $@` | `the hague` becomes `the` and `hague`. |
| A command below `done` | It runs once, after the last round. The variable still holds the last name, so only that branch gets something. |

Not everything needs a loop. `mkdir`, `rm` and `cat` take many names at once. A loop is for commands
that handle one thing at a time, and for doing several steps with each thing.
