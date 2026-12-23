---
id: line-by-line
title: Line by line
module: loops-functions
concept: "Going through a file one line at a time"
introduces: [while read]
reuses: [while, read, for, "<", "||", "[[ ]]", "$1", quoted variables]
check: state
edit: [show.sh]
---

## Story

Above the packing tables hangs a display. `~/show-line.sh "some text"` adds one line to it. Nela
wants to put whole notices there and wrote `~/show.sh` for that. When she ran
`./show.sh packing.txt`, every *word* got a line of its own. The steps in her notice were no longer
indented either.

The display here is only a file, `~/display.txt`. It puts every line in brackets, so you can see the
spaces.

## Goal

Change `~/show.sh` so that `./show.sh FILE` runs `~/show-line.sh` once for every line of the file, in
order, with exactly the text of that line:

- spaces at the beginning of a line stay, and so do backslashes, as in `\\office\labels`
- an empty line in the file is an empty line on the display
- the last line counts too, even if the file ends without a new line after it. Nela's phone saves
  notices like that.

Leave `~/show-line.sh` alone. `rm ~/display.txt` clears the display before another try. The check
brings its own notices.

## Hint 1

`for` goes through words, and `$(cat …)` turns a file into words. You need another loop. You know a
command that takes exactly one line and puts it into a variable. It can do that again and again, as
long as there are lines left.

## Hint 2

`read` fails when there is nothing left to read, so it can stand after `while`. The file goes to the
loop as a whole, at the very end:

```sh
while IFS= read -r line; do
  …
done < FILE
```

`-r` keeps backslashes, as before. `IFS=` directly in front of `read` keeps the spaces at the
beginning and the end of the line.

One problem is left. If the last line has no new line after it, `read` puts it into the variable,
but reports a failure, and the loop ends. When `read` fails, look whether there is something in the
variable all the same.

## Hint 3

"Or else, is there something in it?" is `|| [[ -n $line ]]`:

```sh
while IFS= read -r line || [[ -n $line ]]; do
  …
done < "$1"
```

Inside the loop, run `~/show-line.sh` with `"$line"`. Then try `./show.sh packing.txt` and look at
the display with `cat ~/display.txt`.

## Explanation

**`while read`** goes through a file line by line. Each round, `read` takes the next line. At the end
of the file there is none, `read` fails, and the loop is over.

```sh
while IFS= read -r line || [[ -n $line ]]; do
  ~/show-line.sh "$line"
done < "$1"
```

Every part has a job:

| Part | Without it |
|---|---|
| `IFS=` | Spaces at the beginning and end of a line are lost. `IFS` holds the characters at which Bash splits text, and here it is empty, only for this `read`. |
| `-r` | Backslashes are lost: `\\office\labels` becomes `\officelabels`. |
| `\|\| [[ -n $line ]]` | A last line without a new line after it is lost. |
| `"$line"` in quotes | The line is split into words again, and `~/show-line.sh` only shows the first. |
| `< "$1"` after `done` | The loop waits for you to type. |

Many people only write `while read line` and notice nothing for a long time, because most lines have
no spaces at the beginning and no backslashes. It's worth typing the long form every time.

The `<` belongs after `done`. In `while read -r line < notice.txt`, the file is opened again for every
round. So `read` gets the first line each time, and the loop never ends.

What about `for line in $(cat notice.txt)`? Without quotes, the text is split at every space and at
every new line, so you get words. With quotes, you get one round with the whole file.

Such a loop is for running commands with each line. To search, replace or count, you don't need one:
`grep`, `sed` and `wc` go through all lines by themselves, and much faster.
