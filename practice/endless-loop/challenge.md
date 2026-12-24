---
id: endless-loop
title: A process gone mad
kind: fix
level: Medium
topics: [processes, loops]
check: state
edit: [make-labels.sh]
---

## Task

`~/make-labels.sh` writes an address label for every order: one file in `~/labels` for each file in
`~/orders`. A colleague writes:

> The fan of this machine has been howling for an hour. All I did was start the labels for today, with
> `./make-labels.sh 1001 1040`. On other days that takes a second. I've closed my terminal, but the
> fan doesn't stop, and there are only three labels.

Repair it. In the end:

- the process that has gone mad is stopped,
- `~/print-queue.sh`, which waits for finished labels, is still running,
- `./make-labels.sh FIRST LAST` writes a label for every order from `FIRST` to `LAST` and then ends
  with the same message as ever. Some numbers have no order, because it was cancelled: they get no
  label.

The labels themselves should look as they do now. You don't have to write today's labels: the check
starts the script itself, with several numbers.

## Hint 1

Stop the process first: find it in the list of processes, sorted by processor time or by its name.
Then ask what is special about the place where it got stuck. Which label would have been next?

## Hint 2

Follow the script by hand for the number 1004, which has no order: which line comes after `continue`,
and what is `number` then? Every round of the loop has to change `number`, also a round
that is cut short. (`bash -x ./make-labels.sh 1003 1005` shows the lines as they run. Stop it with
<kbd>Ctrl</kbd>+<kbd>C</kbd>.)

## Explanation

First the fire, then the cause.

```sh
ps aux --sort=-%cpu | head -n 5     # make-labels.sh 1001 1040 is near the top
pkill -f make-labels.sh             # or kill and the process number
```

`-f` compares the whole command line. Try the pattern with `pgrep -af` first: `pkill -f .sh` would stop
the print queue too.

Why did it never end? `ls ~/labels` stops at 1003, and there is no `orders/1004.txt`. For that number
the script runs these lines:

```sh
while [ "$number" -le "$2" ]; do              # 1004 is less than 1040
  if [ ! -f "orders/$number.txt" ]; then      # no such order
    continue                                  # back to the top
  fi
  …
  number=$((number + 1))                      # never reached
done
```

**`continue`** jumps to the next round at once and skips the rest, the counting included. So `number`
stays 1004, the condition stays true, and the loop asks the same question as fast as it can. On
days without a cancelled order nobody noticed.

The safest repair is a loop that does its own counting, because `continue` can't skip it:

```sh
for ((number = $1; number <= $2; number++)); do
```

`for number in $(seq "$1" "$2")` works as well, or a second `number=$((number + 1))` before `continue`.

Usual mistakes:

- **`break` instead of `continue`.** The script ends, but at the first cancelled order, and all later
  ones get no label.
- **Removing the test.** Then a cancelled order gets a label with the address of the order before it:
  its file can't be read, so `name` and `street` keep their old values.
- **Repairing the file while the old process still runs.** It doesn't end because of that. Processes
  have to be stopped.

With every `while` loop, ask what makes its condition false one day, and whether every way through the
loop gets there.
