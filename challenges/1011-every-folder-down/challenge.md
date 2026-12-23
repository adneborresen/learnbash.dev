---
id: every-folder-down
title: Every folder down
module: many-files
concept: "Shell options for file name patterns"
introduces: [shopt]
reuses: [for over files, "*", "$1", quoted variables, "$(( ))"]
check: state
edit: [count-stock.sh]
---

## Story

At the end of the year, the warehouse counts everything. The scanner writes one small file for each
shelf, for example `~/stock/hall-a/aisle-1/shelf-2.count`, with nothing but the number of items in it.
`~/count-stock.sh` adds them up. Tuva uses it for hall C and is happy with it. For the whole warehouse
it reports one single shelf.

## Goal

Change `~/count-stock.sh` so that it counts every `.count` file in the folder it is given, **and in all
folders below it**, however deep. The output keeps its form:

```
$ ./count-stock.sh stock
Shelves: 17, items: 1204
$ ./count-stock.sh stock/hall-d
Shelves: 0, items: 0
```

Hall D is being painted, and there is no `.count` file in it. The script must not print an error message
for such a folder. Try both commands before you change anything.

## Hint 1

The `*` in a pattern never crosses a slash, so `"$1"/*.count` only sees the files directly in the
folder. And if nothing matches, Bash leaves the pattern as it is, and the loop runs once with a file that
doesn't exist. Bash has a switch for each of these two things.

## Hint 2

`shopt -s NAME` switches a shell option on (`-s` for set). You need two of them, before the loop:

- `globstar` gives the pattern `**` a meaning: this folder and all folders below it.
- `nullglob` makes a pattern disappear if nothing matches it. A `for` loop then has nothing to do.

## Hint 3

Add this line above the loop, and change the pattern:

```sh
shopt -s globstar nullglob
for file in "$1"/**/*.count; do
```

The `**` stands alone between two slashes, outside the quotes.

## Explanation

**`shopt`** (shell options) changes how Bash itself behaves. `shopt -s NAME` switches an option on,
`shopt -u NAME` off again, and `shopt` alone lists them all. In a script, the change ends with the
script. These concern patterns:

| Option | Effect |
|---|---|
| `globstar` | `**` between slashes matches any number of folders, also none |
| `nullglob` | a pattern without a match becomes nothing, not itself |
| `dotglob` | `*` and `**` also match names that begin with a dot |

"Also none" is why `stock/reception.count`, directly in the folder, is counted as well.

If `globstar` isn't on, there is no error. `**` simply means the same as `*`, and `"$1"/**/*.count` looks
exactly one folder down. And the two stars only work alone between slashes: `**.count` is no more than
`*.count`.

Why not `find`? You could, and for a million files or a search by age you should. But the loop with `**`
has its advantages: names with spaces are safe without `-print0`, the files come in alphabetical order,
and there is no pipe. That matters here, because `shelves` and `items` are needed after `done`.

Use `nullglob` in scripts, not in your terminal. There it turns a harmless typing error into something
else: `ls *.cuont` becomes a plain `ls` and lists everything, and `rm` or `cp` get fewer names than you
think.

`globstar` came with Bash 4. The old Bash 3.2 that Macs still bring along doesn't have it.
