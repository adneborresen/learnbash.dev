---
id: retry
title: Try again
kind: script
level: Hard
topics: [loops, functions, robust scripts]
check: state
edit: [retry]
---

## Task

The nightly upload fails about once a week, and works again a few seconds later. Write `~/retry`,
which runs any command and tries it again if it fails:

```sh
./retry 5 ./upload.sh "price list.csv"
```

- The first argument is the highest number of attempts. The rest is the command with its arguments,
  which must reach it exactly as they were given: spaces, stars and empty ones included.
- As soon as an attempt succeeds, `retry` ends with exit status 0.
- After a failure it waits before the next attempt: **1 second the first time, then twice as long
  each time** (1, 2, 4, 8 …).
- After the last failure it doesn't wait any more. It ends with the **exit status of the command**
  in the last attempt.
- After each failed attempt there is a message on the error output. The words are up to you, for
  example `Attempt 1 of 5 failed (status 7).` The normal output belongs to the command alone.
- If the number of attempts isn't a whole number from 1 up, or there is no command, there is a
  message on the error output, and exit status 2. The command isn't run.

`~/upload.sh` is a good partner for trying it out: it only works every third time.

## Hint 1

Begin with one attempt: how does a script run a command that it got as arguments, in one piece each?
Then keep its exit status in a variable at once, because the very next command replaces it. The loop
around it has two ways out, success and the last failure.

## Hint 2

After `shift`, `"$@"` with quotes is the command with all its arguments, and on a line of its own it
runs. In `"$@" && exit 0`, a failure goes on to the next line, where `status=$?` still has its exit
status. After `if ! "$@"; then`, however, `$?` is 0. Double the pause with `pause=$((pause * 2))`,
but only sleep if another attempt follows.

## Explanation

```sh
pause=1
for ((attempt = 1; attempt <= times; attempt++)); do
  "$@" && exit 0
  status=$?
  echo "Attempt $attempt of $times failed (status $status)." >&2
  if ((attempt < times)); then
    sleep "$pause"
    pause=$((pause * 2))
  fi
done
exit "$status"
```

`"$@"` as a command is the whole trick. The first argument becomes the name of the command, the
others stay its arguments, each in one piece. `$*`, a string with `eval` or `bash -c "$*"` would
take the arguments apart again, and `price list.csv` would become two files.

The status is easy to lose. `$?` is always about the last command, so it has to be saved before
anything else runs, even before the `echo`. The popular version with `!` is a trap:

```sh
if ! "$@"; then
  status=$?     # always 0: the "not" succeeded
```

Why do the pauses grow? A server that is overloaded doesn't recover if a hundred clients knock every
second. Growing pauses, often called **exponential backoff**, give it air, and still help quickly if
it was only a hiccup. Large systems add a little chance to each pause, so that not all clients come
back at the same moment.

Only repeat what may be repeated. Uploading the same file twice does no harm; sending an order twice
does.

As a function, the same code fits into any script or into your `~/.bashrc`. There, use `return`
instead of `exit`, or the first success ends the whole script:

```sh
retry() {
  local times=$1 pause=1 status attempt
  shift
  …
    "$@" && return 0
  …
  return "$status"
}
```

`curl` has this built in for temporary errors: `curl --retry 5 URL` doubles its pauses, too.
