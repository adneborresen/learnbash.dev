---
id: until-it-works
title: Until it works
module: loops-functions
concept: "Repeating a command until it succeeds, with a limit"
introduces: [while]
reuses: ["$?", if, "(( ))", "$(( ))", exit, ">&2", variables]
check: state
edit: [wake-terminal.sh]
other_ways:
  while-with-a-count: "Here the loop counts, and the call is an `if` inside it. The message for giving up comes after the loop, without a test for the last call."
---

## Story

After the lunch break, the card terminal at the till is asleep. `~/call-terminal.sh` calls it once
and reports with its exit status whether it answered. The first call wakes it up, but it takes a few
more until it reacts. So every day Theo runs the script again and again. Last week he did that for
ten minutes, until someone noticed that the terminal wasn't plugged in.

## Goal

Change `~/wake-terminal.sh` so that it does the calling for him:

- It runs `~/call-terminal.sh` again and again until it succeeds (exit status 0), but **at most 5
  times**.
- When the terminal answers, it makes no more calls and prints which call it was, for example
  `Answered at call 3.`
- If there is no answer to the fifth call either, it prints `No answer after 5 calls.` on the error
  output and ends with exit status 1.

Leave `~/call-terminal.sh` alone. The terminal on this machine is only a pretend one. Every time you
run your script, it answers at the call whose number is in `~/wakes-up-at.txt`, now 3. For a terminal
without a plug, put a large number into that file: `echo 99 > ~/wakes-up-at.txt`.

## Hint 1

A `for` loop needs to know its list in advance, but nobody knows how many calls it will take. This
loop has to look at the exit status after every call. And it has to count, so that it can give up.

## Hint 2

`until COMMAND; do … done` runs the command. If it fails, it runs the lines between `do` and `done`
and then the command again. When the command succeeds, the loop is over. (`while` does the opposite:
it goes on as long as the command succeeds.)

Keep the number of calls in a variable. In the loop, first ask whether that was the last call you
allow, and add 1 if it wasn't.

## Hint 3

```sh
calls=1
until ~/call-terminal.sh; do
  if (( calls == 5 )); then
    …
  fi
  calls=$((calls + 1))
done
echo "Answered at call $calls."
```

Where the dots are, print the message with `>&2` and leave the script with `exit 1`.

## Explanation

**`until`** and **`while`** repeat commands as long as you need, without a list. Both run the command
that follows them and look at its exit status, just like `if`:

| Loop | Goes on as long as the command | Ends when it |
|---|---|---|
| `until COMMAND; do … done` | fails | succeeds |
| `while COMMAND; do … done` | succeeds | fails |

`until ~/call-terminal.sh` means the same as `while ! ~/call-terminal.sh`. Use the one that reads
better. As with `if`, the command can also be a test: `while (( calls < 5 ))` or
`while [ ! -f ready.txt ]`.

This is what happens when the terminal answers the third call:

| `~/call-terminal.sh` | `calls` | Then |
|---|---|---|
| fails | 1 | it isn't 5 yet, so `calls` becomes 2 |
| fails | 2 | it isn't 5 yet, so `calls` becomes 3 |
| succeeds | 3 | the loop is over: `Answered at call 3.` |

**Give every loop that waits a limit.** Without one, a terminal without a plug keeps the script busy
for ever, and nobody gets a message. If you start such a loop by accident, stop it with
<kbd>Ctrl</kbd>+<kbd>C</kbd>. The usual reasons for a loop without an end:

- Nothing in the loop changes what it looks at. Without the line `calls=$((calls + 1))`, `calls` is
  never 5.
- `while` and `until` are mixed up.

`~/call-terminal.sh` takes a second for each call. If the command you repeat fails at once, add a
pause, such as `sleep 5`, which waits for five seconds. Otherwise the loop knocks at the door
hundreds of times a second.
