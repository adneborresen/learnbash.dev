---
id: release-check
title: "Review: release check"
module: first-scripts
concept: "Review: a script that decides and reports"
introduces: []
reuses: ["#!", "$1", if, else, "[ ]", "[[ ]]", "(( ))", exit, ">&2", "$( )", "<", wc, chmod, quoted variables]
check: state
edit: [release-check.sh]
---

## Story

Each new version of the website arrives as a folder. Soraya looks through it before it goes live. In
June she missed that the price list had stopped after nine products, and in October that the front
page wasn't there at all. From now on, a script looks first.

## Goal

Write `~/release-check.sh`, so that `./release-check.sh FOLDER` says whether a folder is ready to go
live. A folder is ready when all of this is true:

| It has | If not, the script reports |
|---|---|
| a file `index.html` | `Missing: index.html` |
| a file `prices.txt` | `Missing: prices.txt` |
| at least 10 lines in `prices.txt` | `Too few prices: 9` (the number of lines) |
| a file `status.txt` that says exactly `approved` | `Not approved` |

- **Everything is fine:** print `Ready: FOLDER` and end with exit status 0.
- **Something is wrong:** report every problem, one per line, on the error output. End with exit
  status 1, and print nothing on the normal output.
- **The argument isn't a folder, or there is none:** report `Not a folder: ` and the argument on the
  error output. End with exit status 1 without looking any further.

There are two folders to try it on: `release-41` is ready, `release-42` has three problems. The check
uses other folders, also with a space in the name. Other messages on the error output don't matter.

## Hint 1

Work in small steps and try the script after each. Begin with an argument that isn't a folder, then
add one test at a time. After a finding, the script has to go on with the next test.

## Hint 2

If you have to go on after a finding, the script must remember that there was one. Give a variable
a value at the beginning, change it whenever you report a problem, and look at it at the very end.

## Hint 3

Test the awkward cases: no argument, a folder with a space in its name, exactly 10 prices, and a
folder where only the first test finds something. After each run, look at the exit status and at
which output the text came from.

## Explanation

This is what a useful script is made of: it takes its input as an argument, asks questions with
exit statuses, compares words and numbers, and reports the result in a way that both people and
other scripts understand. Now this works, too:

```sh
./release-check.sh release-43 && ./publish.sh release-43
```

The one new problem was to **remember**. A test that calls `exit 1` as soon as it finds something is
right when it makes no sense to go on, as with something that isn't a folder. For a list of findings
it is wrong: Soraya would repair one thing, run the script again and be told about the next. A
variable solves that:

```sh
problems=0
if [ ! -f "$folder/index.html" ]; then
  echo "Missing: index.html" >&2
  problems=1
fi
…
if (( problems > 0 )); then
  exit 1
fi
echo "Ready: $folder"
```

Each test may set `problems` to 1, but none sets it back to 0. Otherwise a good test at the end would
hide a bad one at the beginning.

`prices.txt` needs two tests that depend on each other: only count the lines if the file is there.
That is a job for `if` with `elif` or `else`. `wc -l < "$folder/prices.txt"` gives the bare number,
because `wc` doesn't know a file name that it could print.

Your script may look different and be just as good. If it passes, it reports what it should.
