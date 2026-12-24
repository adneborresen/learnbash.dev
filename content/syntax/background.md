---
title: "Background: `&`"
description: Starts a command without waiting for it, so that you or your script can go on at once.
category: Basics
keywords: [run in background, ampersand, parallel, at the same time, asynchronous, job, keep running, detach, pid of last command, run two commands at once]
related: [commands/jobs, commands/wait, commands/nohup, commands/kill, guides/parallel]
exercises: [in-the-background, wait-for-it, keep-it-running]
---

## Start it and go on

With an `&` at the end, Bash starts the command and gives you the prompt back immediately.

```run
sleep 100 &
```

```output
[1] …
```

`[1]` is the job number in this shell, the other number is the process ID. `jobs` lists what is running:

```run
jobs
```

```output
[1]+  Running                 sleep 100 &
```

`kill %1` stops job number 1. When a job has ended, Bash says so before one of the next prompts: `Done`,
`Terminated`, or its exit status.

`fg` brings a job back to the foreground, where Ctrl+C can stop it. If a command is already running and
you want your prompt back, press Ctrl+Z to pause it, then type `bg` to let it go on in the background.

## In a script: do things at the same time

Two slow steps that don't need each other can run side by side. `wait` waits until all of them have
finished.

```run
cat > fetch.sh <<'END'
fetch() {
  sleep "$2"       # a slow server
  echo "$1 fetched"
}
fetch orders 1 &
fetch stock 0.3 &
echo "both started"
wait
echo "both done"
END
bash fetch.sh
```

```output
both started
stock fetched
orders fetched
both done
```

The results come in the order in which the steps finish, not in the order they started.

## Did it work?

The exit status of a line with `&` is always 0: Bash doesn't know yet how it will end. `$!` is the process ID
of the last background command, and `wait` with this number gives you its real status.

```run
cat > check.sh <<'END'
grep -q lamp missing-file.txt &
pid=$!
echo "started: $?"
wait "$pid"
echo "result: $?"
END
bash check.sh
```

```output
started: 0
grep: missing-file.txt: No such file or directory
result: 2
```

## Keep it running after you log out

A background command still belongs to your terminal. It writes to your screen, and it's usually stopped when
the terminal closes. `nohup` protects it from that; send its output to a file:

```sh
nohup ./long-import.sh > import.log 2>&1 &
```

If it's running already, `disown %1` takes job 1 off the shell's list, so that closing the terminal doesn't stop
it. Whatever it prints after that is lost.

For something that must always run, such as a web server, write a systemd service instead.

## Usual mistakes

- **An address with `&` in it.** `curl https://example.com/?page=2&sort=name` runs `curl` in the background
  with half of the address. Put it in quotes.
- **`& ;`** is a syntax error. The `&` already ends the command: `sleep 5 & echo next`.
- **Output in the middle of what you type.** The job still prints to the terminal. What you typed isn't
  lost: Ctrl+L clears the screen and shows your line again. Better, redirect the output from the start.
- **No `wait` at the end of a script.** The script ends while its background commands are still working, and
  whoever started it believes that everything is done.
- **A job that shows `Stopped`** although you didn't press Ctrl+Z wants to read from the keyboard, which it
  can't do in the background. Bring it back with `fg`.
