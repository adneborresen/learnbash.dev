---
title: nohup
description: Starts a command that keeps running after you close the terminal or lose the connection.
category: Processes
keywords: [run in background, keep running after logout, ssh disconnect, survive closing terminal, detach, disown, "ignoring input and appending output"]
usage: nohup COMMAND [ARGUMENT]... &
options: []
related: [commands/jobs, syntax/background, commands/ssh, commands/crontab, guides/processes-and-signals, guides/run-a-script-as-a-service]
exercises: [keep-it-running]
setup: |
  cat > export.sh <<'EOF'
  #!/bin/bash
  echo "export started"
  sleep 60
  echo "export finished"
  EOF
  chmod +x export.sh
---

## Start something long and leave

```run
nohup ./export.sh > export.log 2>&1 &
```

```output
[1] …
```

Each part has its job:

| Part | Why |
|---|---|
| `nohup` | the command ignores the `HUP` signal, which is sent when a terminal closes |
| `> export.log 2>&1` | the output and the errors go to a file |
| `&` | it runs in the background and you get the prompt back |

You can now close the window or log out. When you come back, look for the process and at the log:

```run
sleep 1; pgrep -a export.sh
cat export.log
```

```output
… /bin/bash ./export.sh
nohup: ignoring input
export started
```

`tail -f export.log` follows the log while it grows.

## See that it works

This sends the signal that a closing terminal would send. The export is still there afterwards:

```run
kill -HUP $!; sleep 1; jobs
kill $!; sleep 1
```

```output
[1]+  Running                 nohup ./export.sh > export.log 2>&1 &
[1]+  Terminated              nohup ./export.sh > export.log 2>&1
```

`nohup` only protects from `HUP`. A normal `kill` still ends the command, and so does a restart of the
machine.

## Without a log file

If you don't redirect the output, `nohup` adds it to a file called `nohup.out` in the current folder (or in
your home folder, if you may not write there):

```run
nohup echo "export finished"
cat nohup.out
```

```output
nohup: ignoring input and appending output to 'nohup.out'
export finished
```

## It's already running

You can't add `nohup` afterwards, but this has the same effect. Press Ctrl+Z to pause the program, then:

```sh
bg          # go on in the background
disown      # forget the job, so that closing the terminal doesn't end it
```

What it prints still goes to the old terminal, and is lost once that's closed.

## When something else fits better

- **[`tmux`](/commands/tmux/) or `screen`** keep a whole terminal alive on the server. You can come back and go on typing. Better
  for anything that asks questions.
- **`cron`** for work at fixed times.
- **A systemd service** for programs that should always run and start again after a restart.

## Usual mistakes

- **Forgetting the `&`.** `nohup` doesn't put anything in the background by itself.
- **The command asks a question**, such as a password. With `nohup` it can't read the keyboard, so it fails.
  Prepare everything beforehand.
- **`nohup cd /srv && ./export.sh`**: only the first command is protected, and `cd` isn't a program. Use
  `nohup bash -c 'cd /srv && ./export.sh' &`, or a script.
- **`nohup my_function`** gives `No such file or directory`. It can only start programs and scripts.
