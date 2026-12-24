---
title: killall
description: Ends all processes that have exactly this name; pidof only prints their process IDs.
category: Processes
keywords: [kill all processes, kill by name, stop all, pidof, get PID by name, "no process found", end every instance]
usage: killall [OPTION]... NAME...
options:
  - flags: ["-i", "--interactive"]
    text: Ask before each process whether it should get the signal.
  - flags: ["-u", "--user"]
    arg: USER
    text: Only take processes of this user.
  - flags: ["-w", "--wait"]
    text: Wait until all of the processes have ended.
  - flags: ["-v", "--verbose"]
    text: Report each process that was sent the signal.
  - flags: ["-q", "--quiet"]
    text: Print no message when there is no process with this name.
  - flags: ["-I", "--ignore-case"]
    text: Ignore the difference between upper and lower case in the name.
  - flags: ["-r", "--regexp"]
    text: Take the name as a regular expression, which may match several programs.
  - flags: ["-e", "--exact"]
    text: Only accept an exact match for names longer than 15 characters.
  - flags: ["-o", "--older-than"]
    arg: TIME
    text: Only take processes that were started longer ago than this, such as 2h.
  - flags: ["-y", "--younger-than"]
    arg: TIME
    text: Only take processes that were started more recently than this, such as 10m.
  - flags: ["-s", "--signal"]
    arg: SIGNAL
    text: Send this signal instead of TERM.
  - flags: ["-KILL", "-9"]
    text: End the processes at once, without a chance to save or clean up.
  - flags: ["-HUP", "-1"]
    text: Tell the processes that their terminal is gone. Many services read their settings again instead.
  - flags: ["-l", "--list"]
    text: List the names of all signals.
related: [commands/pkill, commands/pgrep, commands/kill, howto/stop-a-program-by-name, guides/processes-and-signals]
exercises: [ask-it-to-stop, runaway-service]
setup: |
  for name in label-printer label-printer-test; do
    printf '#!/bin/bash\nexec 3<> <(:)\nread -r _ <&3\n' > "$name"
    chmod +x "$name"
  done
---

## End every process with this name

Look first at what's running, then stop it. `killall` takes the exact name, so the test version stays:

```run
./label-printer invoices &
./label-printer parcels &
./label-printer-test &
pgrep -a label
(killall label-printer; sleep 1)
```

```output
[1] …
[2] …
[3] …
… /bin/bash ./label-printer invoices
… /bin/bash ./label-printer parcels
… /bin/bash ./label-printer-test
[1]   Terminated              ./label-printer invoices
[2]-  Terminated              ./label-printer parcels
```

The second of `sleep 1` gives the programs time to end. Thanks to the brackets, Bash reports both of them together after it.

Like [`kill`](/commands/kill/), it sends the signal `TERM`, which asks a program to stop. `killall -KILL NAME` is the last
resort for one that doesn't react.

It prints nothing when it has worked. If nothing has this name, it says so:

```run
killall label-printer
```

```output
killall: label-printer: no process killed
```

The usual version for Linux says `label-printer: no process found`. The exit status is 1 in both cases.

## On other systems it can mean something else

On Linux, on a Mac and on FreeBSD, `killall` ends processes by name. On Solaris, AIX and some other commercial Unix systems it
ends **every process it may**, because it's a tool for shutting down. As root, that stops the whole server. If you don't know
the system, use [`pkill`](/commands/pkill/), which works by name wherever it exists.

On a Mac, the options differ too: `killall -s NAME` only shows what it would do. On Linux, `-s` wants the name of a signal.

## killall or pkill?

| | `killall NAME` | `pkill PATTERN` |
|---|---|---|
| Matches | the whole name | any part of the name |
| `label` also ends `label-printer` | no | yes, unless you add `-x` |
| Looks at the options of the program | no | with `-f` |
| Shows beforehand what it would hit | `-i` asks for each | `pgrep -a` with the same pattern |

So `killall` is safer when you type quickly. `pkill` can do more, and its partner `pgrep` shows what will happen.

## Ask, wait, and choose

The usual version for Linux has some useful options. The one on this machine is smaller and only knows `-q`, `-l` and the
signals.

```sh
killall -i label-printer        # ask for each one
killall -w label-printer        # come back when all of them have ended
killall -u ada label-printer    # only Ada's
killall -o 2h label-printer     # only those that have run for more than two hours
```

`-w` is useful in a script that starts the program again right afterwards. It waits for ever if one of them ignores the
signal, so put a limit in front: `timeout 10 killall -w label-printer`.

## Only the numbers: pidof

`pidof` finds processes by their exact name and prints their IDs on one line:

```run
sleep 300 &
sleep 400 &
pidof sleep
```

```output
[4] …
[5] …
… …
```

To find scripts too, it needs `-x`. `-s` prints only one number, and the exit status says whether there was any:

```run
if pidof -x label-printer-test > /dev/null; then echo "running"; fi
pidof -x label-printer || echo "not running"
```

```output
running
not running
```

[`pgrep`](/commands/pgrep/) does the same and more: it can also show the commands, or limit the search to one user.

## Usual mistakes

- **`no process found`, although it runs.** Programs written in Python or Java are called `python3` or `java`, and a script
  started with `bash label-printer` is called `bash`. Use `pkill -f`.
- **`killall python3`** ends everything that runs in Python, not only your program. Look with `pgrep -a python3`, then use
  `kill` with the right number.
- **`Operation not permitted`**: some of the processes belong to somebody else. Yours have been sent the signal anyway.
- **It comes back.** A service is started again by systemd. Use `systemctl stop NAME`.
- **The shell can't find `killall`.** On small systems it's missing. It's in the package `psmisc`; `pkill` is usually there.
