---
id: wait-for-it
title: Wait for it
module: processes
concept: "Waiting for background commands, and asking how they ended"
introduces: [wait]
reuses: ["&", "$?", variables, quoted variables, "||", if, exit, ">&2"]
check: state
edit: [stocktake.sh]
---

## Story

Every evening, `~/stocktake.sh` counts the goods in the north and in the south warehouse and adds up the
two results. To save time, Dimitri has put an `&` behind both counts, so that they run at the same time.
It is much faster now. It is also wrong: the total it prints is always the one from the evening before.

## Goal

Run `./stocktake.sh`, look at the total, and compare it with `cat ~/north.txt ~/south.txt` a few seconds
later. Then change `~/stocktake.sh`:

- Both counts still run **at the same time**.
- The total is printed when **both** have finished. With today's numbers that is `Total: 4210 pieces`.
- If one of the counts fails, whichever it is, there is **no** total. Instead, the script prints a message
  of your choice on the error output and ends with status 1.

Leave `~/count-stock.sh` alone. It counts one warehouse, writes the result into a file, and ends with
status 1 if the scanners there don't answer. To see that, switch them off with
`echo south > ~/switched-off.txt`. An empty file switches them on again.

## Hint 1

`&` means "don't wait", and the script takes that literally: it adds up the numbers while the counting has
only just begun. At one point it does have to wait, and to learn how each of the two counts ended.

## Hint 2

`wait` does both. `wait PID` waits until that background command has finished, and ends with the same
status as the command. The process ID of the command you have just put in the background is in `$!`. The
next `&` replaces it, so save it in a variable at once.

## Hint 3

```sh
~/count-stock.sh north &
north=$!
```

Do the same for the south. Then, before the total:

```sh
wait "$north" || failed=yes
wait "$south" || failed=yes
```

If `$failed` is `yes` after that, print a message with `>&2` and `exit 1`.

## Explanation

With `&`, a script can do several things at once. But then it also has to say where the threads come
together again. That is what **`wait`** is for:

| Command | Waits for | Its exit status |
|---|---|---|
| `wait` | everything this script has put in the background | always 0 |
| `wait "$north"` | this one process | that of the process |

Without `wait`, the total came from the files that were there at that moment, and those were yesterday's.
Nothing looks wrong about that, there isn't even an error message. A mistake of this kind can go unnoticed
for weeks.

**`$!`** is the process ID of the last command that was started with `&`. There is only one `$!`, so it has
to be saved before the next command goes into the background.

Usual mistakes:

- **`wait` alone.** The total is right, as long as nothing goes wrong. But this form doesn't tell you when
  a count has failed, and the script adds up an old number.
- **`wait "$north" "$south" || …`** waits for both, but reports only the status of the last one.
- **`sleep 5` instead of `wait`.** On most evenings that is too long, and on the evening when the scanners
  are slow, too short.
- **Asking `$?` right after `&`.** A command in the background has only just started. The status is always
  0 there.

It doesn't matter which of the two finishes first. If the south is done while the script is still waiting
for the north, its status is kept until you ask for it.

A script can only wait for processes that it has started itself. For any other, `wait` says that it "is
not a child of this shell".
