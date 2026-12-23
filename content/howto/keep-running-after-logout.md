---
title: How do I keep a program running after I log out?
description: "Start it in tmux and come back to it later, or with nohup if it needs nothing from you. What to do if it's already running."
category: Programs and the machine
keywords: [keep process running, ssh disconnect, survive logout, close terminal without killing, nohup, disown, tmux, screen, run in background on server]
related: [commands/tmux, commands/nohup, commands/jobs, guides/processes-and-signals, guides/run-a-script-as-a-service, howto/tell-me-when-it-is-done]
exercises: [keep-it-running, pause-and-resume, in-the-background]
setup: |
  cat > import.sh <<'XSETUPX'
  #!/bin/bash
  echo "import started"
  sleep 3
  echo "import finished"
  sleep 60
  XSETUPX
  chmod +x import.sh
---

```sh
tmux new -s import        # opens a terminal inside the terminal
./import.sh               # start the program in it
# press Ctrl+B, then D: you're back outside, and the program goes on
tmux attach -t import     # later: look at it again
```

When you close a terminal or lose the connection, the programs in it are told to end. `tmux` keeps a terminal of its own on
the server that doesn't belong to your connection. You can log out, come back from another computer, and see everything the
program has printed. The page about [tmux](/commands/tmux/) shows more keys.

`-d` starts it without showing it, which also works in a script:

```run
tmux new -d -s import ./import.sh
tmux ls
```

```output
import: 1 windows (created …)
```

## It asks nothing, and you only want the result

Then `nohup` is enough. It's on every system, and the output goes to a file:

```run
nohup ./import.sh > import.log 2>&1 &
```

```output
[1] …
```

```run
sleep 5
cat import.log
```

```output
nohup: ignoring input
import started
import finished
```

[`nohup`](/commands/nohup/) explains each part of that line.

## It's already running

Press Ctrl+Z to pause it, then:

```sh
bg          # let it go on in the background
disown      # closing the terminal doesn't concern it any more
```

You can't get its output back later. What it prints after you've left is lost, and some programs stop at the first line they
can't print.

## Which one?

| You want | Use |
|---|---|
| to come back, to look or to type something | `tmux` |
| to start it, leave, and read a file later | `nohup … &` |
| that it always runs, also after a restart | [a systemd service](/guides/run-a-script-as-a-service/) |
| that it runs every night | [cron](/guides/cron/) |

## Usual mistakes

- **Started on your own computer**, over a connection such as `ssh web01 ./import.sh`. Log in first, start `tmux` *there*,
  then the program.
- **Only `&`.** It gives you the prompt back but doesn't protect the program when the terminal closes or the connection breaks
  off. That it went on once, after you typed `exit`, proves nothing.
- **Even `tmux` is gone after logging out**, and what you started with `nohup`. Some systems end everything a user has started
  (`KillUserProcesses=yes` in systemd). There, type `loginctl enable-linger` once and start it with
  `systemd-run --user --scope tmux new -s import`.
