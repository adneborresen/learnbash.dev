---
title: watch
description: Repeats a command every two seconds and shows its latest output on the full screen.
category: Processes
keywords: [repeat a command, refresh, monitor, run every second, live view, poll]
usage: watch [OPTION]... COMMAND
options:
  - flags: ["-n", "--interval"]
    arg: SECONDS
    text: Wait this long between two runs, instead of two seconds.
  - flags: ["-d", "--differences"]
    text: Highlight what has changed since the last run.
  - flags: ["-t", "--no-title"]
    text: Leave out the header with the command and the time.
  - flags: ["-g", "--chgexit"]
    text: Stop as soon as the output changes.
  - flags: ["-e", "--errexit"]
    text: Stop repeating when the command fails, and leave after a key press.
  - flags: ["-c", "--color"]
    text: Show the colours that the command prints.
  - flags: ["-b", "--beep"]
    text: Beep when the command fails.
  - flags: ["-x", "--exec"]
    text: Start the command directly, without a shell in between.
related: [commands/tail, commands/top, commands/sleep, syntax/while-loop, commands/clear]
exercises: []
setup: |
  echo "import: running" > status.txt
---

## Repeat a command

```sh
watch ls -l uploads
```

The screen shows the output of `ls -l uploads` and is renewed every two seconds. Press Ctrl+C to stop. On this
machine you can try it with `watch date` or `watch -n 1 'ps aux | tail -n 5'`.

Useful examples:

| Command | Shows |
|---|---|
| `watch -n 1 date` | a clock |
| `watch -d df -h` | the free disk space, with changes highlighted |
| `watch -d 'ls -lh backup.tar.gz'` | how a file grows |
| `watch -n 10 'curl -sI http://localhost/ \| head -n 1'` | whether the website answers |

## Quote the command

Without quotes, your shell sees `|`, `>` and `$` first. `watch ps aux | grep nginx` sends the full-screen
output of `watch` into `grep`, which shows nothing useful. In quotes, everything belongs to the repeated
command:

```sh
watch 'ps aux | grep [n]ginx'
```

Take single quotes. In double quotes, `$(date)` or `$count` would be filled in once and never change again.

## Wait until something changes

With `-g`, `watch` ends when the output is different from the time before. That tells you when a long job is
finished:

```run
(sleep 3; echo "import: done" > status.txt) &
watch -g -n 1 cat status.txt > /dev/null; cat status.txt
```

```output
[1] …
...
import: done
...
```

You don't need to see the screen here, so it goes to `/dev/null`. To run a command each time a file changes, see
[react when a file changes](/howto/react-when-a-file-changes/).

## When `watch` isn't the right tool

- **For a log file**, `tail -f` is better. It shows every new line, and you can scroll back.
- **For processes**, use `top`.
- **In a script**, use a loop with `sleep`. `watch` is made for people looking at a screen:

```sh
while sleep 5; do date; df -h /; done >> disk.log
```

## Usual mistakes

- **`watch ll` says `not found`.** The command runs in `sh`, which doesn't know your aliases and functions.
- **Lines are missing at the bottom.** Only what fits on the screen is shown. Add `| head` or `| tail` inside
  the quotes.
- **Repeating something heavy.** `watch -n 1 du -sh /` starts to read the whole disk again and again. Choose a
  longer time.
- **`watch: command not found` on a Mac.** It isn't part of the system there (`brew install watch`).
