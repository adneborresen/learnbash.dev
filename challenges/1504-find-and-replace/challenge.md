---
id: find-and-replace
title: Find and replace
module: vi
concept: "Searching in vi, and replacing in the whole file"
introduces: [":%s"]
reuses: ["sed s", ":wq", ":q!", dd, grep, less]
check: state
show_solution: false
---

## Story

The parcel service Comet Parcels has been sold, and from today its name is Lark Parcels. The old name is all
over the page about delivery, `~/website/delivery.txt`, and Rosa wants it gone before the first customer asks.
You are on the web server. There is no `nano` here either, only `vi`.

Not everything called Comet belongs to that company, though.

## Goal

Correct `~/website/delivery.txt` and save it:

- `Comet Parcels` becomes `Lark Parcels` everywhere, also where it is on a line twice.
- Everything else stays as it is, down to the last comma.

Look before you replace. Open the file in `vi`, search for `Comet`, and go from one match to the next: what else
has that name?

## Hint 1

You know both halves of this already. Searching works with the same keys as in `less`. And for replacing, `vi`
understands a command that you know from `sed`. It only has to be told that you mean the whole file and not
just the line you are in.

## Hint 2

In normal mode:

| Type | Does |
|---|---|
| `/word` and <kbd>Enter</kbd> | goes to the next place with that word |
| `n` | goes on to the one after it |
| `:s/old/new/g` and <kbd>Enter</kbd> | replaces in this line |
| `:%s/old/new/g` and <kbd>Enter</kbd> | replaces in all lines |

You will find a street and a kite. Choose the old text so that neither of them matches.

## Hint 3

Open `vi ~/website/delivery.txt`, and look around with `/Comet`, <kbd>Enter</kbd>, and `n` a few times. Then type

```
:%s/Comet Parcels/Lark Parcels/g
```

and press <kbd>Enter</kbd>. If the result isn't what you wanted, `u` takes all of it back. Otherwise save it with
`:wq`.

## Explanation

**Searching** is the quickest way to move in a long file, and it works as in `less`:

| Type | Does |
|---|---|
| `/word` and <kbd>Enter</kbd> | goes to the next match |
| `n` | goes to the one after it, and from the last one back to the first |
| `N` | goes in the other direction |

Capital letters matter. If there is no such word, `vi` says `Pattern not found`.

**Replacing** is the `s` command that you know from `sed`, with an address in front of it:

```
:%s/Comet Parcels/Lark Parcels/g
 ││ │             │            └ all of them, not only the first on each line
 ││ │             └ the new text
 ││ └ the old text
 │└ substitute
 └ all lines of the file
```

Two characters decide how much is replaced, and both are easily forgotten:

| Command | Replaces |
|---|---|
| `:s/old/new/` | the first match in the line where the cursor is |
| `:s/old/new/g` | all matches in this line |
| `:%s/old/new/` | the first match in every line |
| `:%s/old/new/g` | all matches in the file |

`sed` goes through all lines by itself, and an editor works on the one you are in. That's why `vi` needs the `%`,
and `sed` doesn't. `:5,20s/old/new/g` replaces only in lines 5 to 20.

Afterwards, `vi` shows the last line it has changed. The others are out of sight, so check them. Search for the
old word once more with `/Comet`: here, the kite and the street should be the only matches left. If it
went wrong, one `u` undoes the whole replacement.

The other usual mistake is an old text that is too short. `:%s/Comet/Lark/g` would have sent all returns to
14 Lark Street.

If the text itself contains a slash, use another character between the parts, as with `sed`:
`:%s#and/or#or#`. In Vim, the old text is a pattern, so `.` and `*` have a special meaning there. The `vi` on
this machine takes them literally.
