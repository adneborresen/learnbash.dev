---
title: script
description: Records a terminal session, the commands and everything they print, in a file that you can read or replay later.
category: Processes
keywords: [record terminal, save terminal output, log a session, save commands and output, typescript, replay terminal session, scriptreplay, document what I did, colour output in a pipe, fake terminal]
usage: script [OPTION]... [FILE]
options:
  - flags: ["-c", "--command"]
    arg: COMMAND
    text: Record this one command instead of a new shell.
  - flags: ["-a", "--append"]
    text: Add to the end of the file instead of replacing it.
  - flags: ["-q", "--quiet"]
    text: Show no messages on the screen at the start and the end; the file still gets them.
  - flags: ["-e", "--return"]
    text: End with the exit status of the recorded command.
  - flags: ["-f", "--flush"]
    text: Write everything to the file immediately, so that others can follow it with tail -f.
  - flags: ["-T", "--log-timing"]
    arg: FILE
    text: Also save when each piece of output appeared, for scriptreplay.
  - flags: ["-O", "--log-out"]
    arg: FILE
    text: Write what appears on the screen to this file.
  - flags: ["-I", "--log-in"]
    arg: FILE
    text: Record everything you type, passwords included.
related: [commands/tee, howto/screen-and-file-at-once, commands/history, commands/tmux, howto/write-a-log]
exercises: [watch-and-keep]
setup: |
  printf 'lamp;12\nbookend;5\n' > stock.csv
  cat > import.sh <<'SCRIPT'
  #!/bin/bash
  for order in 1001 1002 1003; do
    echo "order $order imported"
    sleep 0.3
  done
  SCRIPT
  chmod +x import.sh
---

## Record what you do

`script` starts a new shell inside your terminal. Work as usual, and `exit` ends the recording:

```run
script session.log
wc -l stock.csv
grep lamp stock.csv
exit
```

```output
Script started, output log file is 'session.log'.
2 stock.csv
lamp;12
exit
Script done.
```

The file now contains everything that was on the screen: the prompt, your commands, their output and the error messages.

```run
cat session.log
```

```output
Script started on …
learner@learnbash:~$ wc -l stock.csv
2 stock.csv
learner@learnbash:~$ grep lamp stock.csv
lamp;12
learner@learnbash:~$ exit
exit

Script done on …
```

That helps when you change something on a server and want to know afterwards what you did, or when a colleague should see the whole
way to an error. Without a file name, it writes to a file called `typescript`.

## Only one command

With `-c`, it records a single command and ends by itself. `-q` leaves out the messages on the screen:

```run
script -q -c ./import.sh import.log
```

```output
order 1001 imported
order 1002 imported
order 1003 imported
```

If you don't need the look of a terminal, `./import.sh 2>&1 | tee import.log` does the job, and gives a cleaner file. See
[`tee`](/commands/tee/).

## Play it back

`-T` also saves the timing. `scriptreplay` then shows the session as it happened, `-d 2` twice as fast, and `-m 1` never waits longer
than a second:

```run
script -q -T times.log -c ./import.sh import.log
scriptreplay -T times.log import.log
```

```output
order 1001 imported
order 1002 imported
order 1003 imported
order 1001 imported
order 1002 imported
order 1003 imported
```

It only prints. The commands don't run a second time.

## Make a program believe in a terminal

Many programs leave out colours, or hold back their output, when they write to a pipe. Under `script` they have a terminal:

```run
ls --color=auto | cat -v
script -q -c 'ls --color=auto' /dev/null | cat -v
```

```output
import.log
import.sh
session.log
stock.csv
times.log
import.log  ^[[0m^[[01;32mimport.sh^[[0m  session.log  stock.csv  times.log^M
```

`^[[01;32m` switches to green. The recording itself goes to `/dev/null`. In a script or in CI, add `-e`, as in
`script -q -e -c './import.sh' /dev/null`. Otherwise `script` reports success even if the command failed.

## Make the file readable

The recording also has the invisible codes for colours, and every correction you typed. An editor shows them as `^[[01;32m` and
`^M`. `less -R session.log` displays them properly. This removes most of them:

```sh
sed 's/\x1b\[[0-9;?]*[A-Za-z]//g; s/\r//g' session.log > clean.txt
```

Programs that fill the whole screen, such as `vim`, `top` or `less`, leave nothing readable in the file. For these, save the timing as
well and watch them with `scriptreplay`.

## Usual mistakes

- **Forgetting that it's running.** The prompt looks as always. `ps -o comm= -p $PPID` prints `script` if this shell is being recorded.
  `exit` or Ctrl+D ends it, and the message `Script done.` confirms it. Closing the window ends it too.
- **The old recording is gone.** `script session.log` replaces the file. Use `-a`, or a name with the date:
  `script "session-$(date +%F-%H%M).log"`.
- **Secrets in the file.** A password that you type at a password prompt isn't shown, so it isn't recorded. Everything a command prints is.
  Look through the file before you pass it on.
- **It has nothing to do with shell scripts.** To save commands so that you can run them again, write them
  [into a file](/syntax/shebang/). `history` lists what you typed.
- **On a Mac** there's no `-c`. The command comes after the file: `script session.log ./import.sh`.
