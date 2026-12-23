---
id: failure-in-the-middle
title: Failure in the middle
module: robust-scripts
concept: "set -o pipefail: a pipe fails if any part of it fails"
introduces: ["pipefail"]
reuses: ["|", if, else, "$?", "sort -nr", "set -e", ">&2"]
check: state
edit: [sales.sh]
---

## Story

After closing time, `~/sales.sh` fetches the day's sales from a till and sorts them, highest first.
Adwoa wrote it with care: if something goes wrong, it says so and fails. Yesterday the connection to
till 2 broke off after three sales out of 48. The script said `Till 2: complete.`, and the
bookkeeping was 1,900 euros short.

## Goal

Change `~/sales.sh` so that it notices when a till can't be read to the end. The program
`~/read-till`, which fetches the sales, does report this. Try both tills:

- `./sales.sh 2`: the connection breaks off. The script doesn't say `complete`. It prints
  `Till 2: something is missing.` on the error output and ends with exit status 1.
- `./sales.sh 1`: this till works. As before, all sales are in `~/sales-1.txt`, highest first, and
  the script prints `Till 1: complete.`

What has arrived from a broken till may stay in its file. Leave `~/read-till` alone.

## Hint 1

Everything after `else` is already right. It just never runs. The script asks "did it work?" about
a pipe. A pipe consists of several commands: whose exit status is the answer?

## Hint 2

It is the status of the last command, and `sort` has no trouble sorting three lines. Bash has a
setting that makes the whole pipe fail if any command in it fails. It is called `pipefail`. Settings
with a long name are switched on with `set -o` and the name.

## Hint 3

One line is enough. It goes above the `if`:

```sh
set -o pipefail
```

Then try `./sales.sh 2` and `./sales.sh 1`.

## Explanation

The exit status of a pipe is the status of its **last** command. All others can fail without anybody
noticing. You met this with `./print-labels | tail -n 1`, where the 31 got lost.

**`set -o pipefail`** changes the rule: the pipe only succeeds if every command in it does. Otherwise it
has the status of the last one that failed.

| `read-till` | `sort` | Pipe, normally | Pipe, with `pipefail` |
|---|---|---|---|
| 0 | 0 | 0 | 0 |
| 5 | 0 | **0** | 5 |
| 5 | 2 | 2 | 2 |

It only changes the status. All commands in a pipe start together and run to their end, so
`~/sales-2.txt` still contains the three sales that arrived. The script now knows that it can't trust
them.

`set -e` wouldn't have helped by itself. It looks at the status of the pipe, too, and that was 0. The two
work well together, and with `set -u` they are so common that many scripts begin with all three:

```sh
set -euo pipefail
```

You now know what each part does, and what it doesn't. For `pipefail`, there are two situations to
remember:

- `grep` in a pipe ends with 1 if it finds nothing, and then the whole pipe "fails".
- `sort big-file.txt | head -n 1` can fail with status 141. `head` leaves as soon as it has its line, and
  a command that goes on writing into the pipe is stopped. Here nothing is wrong.

The setting belongs at the top, before the first pipe. Below a pipe it only counts for the next one.
