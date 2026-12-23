---
title: tmux
description: Keeps a terminal alive when you log out or lose the connection, and shows several terminals in one window.
category: Processes
keywords: [terminal multiplexer, screen, keep session alive, ssh disconnect, detach, reattach, split terminal, split screen, panes, tabs in terminal, Ctrl+B]
usage: tmux [COMMAND [OPTION]...]
options:
  - flags: ["-s"]
    arg: NAME
    text: With new, give the session this name.
  - flags: ["-t"]
    arg: NAME
    text: Say which session, window or pane is meant, such as import, or import:2 for its window number 2.
  - flags: ["-d"]
    text: With new, start the session without showing it. With attach, disconnect other terminals from it first.
  - flags: ["-A"]
    text: With new, go to the session if there is already one with this name.
  - flags: ["-n"]
    arg: NAME
    text: With new or new-window, give the new window this name.
  - flags: ["-c"]
    arg: FOLDER
    text: With new, new-window or split-window, start in this folder.
  - flags: ["-h"]
    text: With split-window, put the new pane on the right instead of below.
  - flags: ["-v"]
    text: With split-window, put the new pane below, as it does without an option.
  - flags: ["-g"]
    text: With set, change the setting for all sessions, not only for this one.
  - flags: ["-p"]
    text: With capture-pane, print the text of the pane instead of storing it for pasting.
  - flags: ["-L"]
    arg: NAME
    text: Use a tmux server of its own with this name, separate from the usual one.
  - flags: ["-f"]
    arg: FILE
    text: Read the settings from this file instead of ~/.tmux.conf.
related: [commands/nohup, commands/ssh, commands/jobs, howto/keep-running-after-logout, guides/processes-and-signals]
exercises: [keep-it-running]
setup: |
  cat > import.sh <<'XSETUPX'
  #!/bin/bash
  echo "order 1007 imported"
  echo "order 1012 imported"
  sleep 100
  XSETUPX
  chmod +x import.sh
  printf 'order,total\n1007,89.50\n1012,240.00\n' > orders.csv
---

## Start, leave, come back

```sh
tmux new -s import        # start a session called import
./import.sh               # work in it as usual
                          # press Ctrl+B, let go, press D: you're out again
tmux ls                   # which sessions are there?
tmux attach -t import     # go back in
```

`tmux` opens a terminal inside your terminal. The outer one may go: you log out, the connection breaks, the laptop closes.
The inner one stays on the server, with everything that runs in it, until you come back. To try it here, press **Open a
terminal** above.

If you've forgotten the name, `tmux attach` alone goes to the session you used last.

## Sessions, windows, panes

- A **session** is what you leave and come back to. One for each piece of work is a good rule.
- A **window** fills the screen, like a tab in a browser. A session can have several. The bar at the bottom lists them,
  with a `*` at the one you see.
- A **pane** is a part of a window. Split one to see a log next to the command that writes it.

## Keys

All of them begin with Ctrl+B. Press it, **let go**, then press the key:

| Key after Ctrl+B | Does |
|---|---|
| `d` | leaves the session, which goes on |
| `s` | shows all sessions to choose from |
| `c` | opens a new window |
| `n`, `p`, `0` to `9` | goes to the next, the previous, or this window |
| `w` | shows all windows to choose from |
| `,` | renames the window |
| `%`, `"` | splits into left and right, into top and bottom |
| Arrow keys, `o` | goes to the pane in this direction, to the next one |
| `z` | makes this pane fill the window, and small again |
| `x` | closes the pane, after a question |
| `[` | scrolls back: arrows and Page Up, `q` ends it |
| `?` | shows all keys; `q` ends the list |

`exit` closes a pane as well. When the last one is closed, the session ends.

## From a script, without keys

`-d` starts a session without showing it. If you add a command, it runs that instead of a shell, and the session ends
with it:

```run
tmux new -d -s import ./import.sh
tmux ls
```

```output
import: 1 windows (created …)
```

`capture-pane -p` prints what's on the screen of a session:

```run
sleep 2; tmux capture-pane -p -t import | head -n 2
```

```output
order 1007 imported
order 1012 imported
```

`send-keys` types into it, and `Enter` presses Enter. A new shell needs a moment before it's ready:

```run
tmux new -d -s work; sleep 6
tmux send-keys -t work 'wc -l orders.csv' Enter; sleep 3
tmux capture-pane -p -t work
```

```output
...
3 orders.csv
...
```

## End a session

```run
tmux kill-session -t work
tmux ls
```

```output
import: 1 windows (created …)
```

Whatever runs in it is ended too. `tmux kill-server` does it for all sessions.

## Settings

Two lines in `~/.tmux.conf` make it more comfortable: the mouse can choose panes and scroll, and `tmux` remembers more lines
than the usual 2000:

```sh
set -g mouse on
set -g history-limit 20000
```

`tmux` reads the file when its first session starts. If it's running already, `tmux source ~/.tmux.conf` reads it again, and
the number of lines then counts for new windows. With the mouse on, hold Shift in most terminals to select text for copying
as before.

## Usual mistakes

- **`exit` instead of Ctrl+B D.** `exit` ends the shell, and with it the session.
- **`sessions should be nested with care`**: you're in `tmux` already. Ctrl+B and `s` changes to another session.
- **A `tmux` on the server inside one on your own computer.** The outer one takes the keys. Press Ctrl+B twice to
  reach the inner one.
- **`no server running`, or `error connecting to /tmp/tmux-…`**: there's no session. They don't survive a restart of the
  machine. Or you started it as another user: try `sudo tmux ls`.
- **`duplicate session: import`**: it's there already. `tmux new -A -s import` starts it or goes back to it, whichever fits.
- **The window is small, with dots around it.** The session is also open in a smaller terminal. `tmux attach -d` disconnects
  that one.
- **The server only has `screen`.** The idea is the same: `screen -S import`, Ctrl+A and `d`, `screen -r import`.
