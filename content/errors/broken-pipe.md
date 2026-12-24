---
title: "Broken pipe"
description: A program was still writing, but the one that should read had already finished. In a pipeline mostly harmless; with ssh, the connection was lost.
category: Running commands
keywords: ["write error: Broken pipe", "client_loop: send disconnect: Broken pipe", "packet_write_wait", "BrokenPipeError: [Errno 32] Broken pipe", SIGPIPE, EPIPE, "exit status 141", "ssh disconnects"]
related: [syntax/pipe, commands/head, syntax/strict-mode, commands/ssh]
exercises: [failure-in-the-middle]
---

## What it means

In a pipeline, the program on the left writes and the one on the right reads. When the reader stops
early, there is nobody left to write to. That's normal: `head` stops as soon as it has its lines.

```run
seq 100000 | head -n 2
```

```output
1
2
```

`seq` had tens of thousands of lines left. The system stopped it with a signal, SIGPIPE, and it ended
without a word. Its exit status is 141, which is 128 plus 13, the number of the signal:

```run
seq 100000 | head -n 2; echo "${PIPESTATUS[@]}"
```

```output
1
2
141 0
```

## When the message appears

The signal can be switched off. systemd does that for its services, and some programs for everything
they start. Then `seq` isn't stopped, its next attempt to write fails, and it says so. `trap '' PIPE`
switches it off here:

```run
(trap '' PIPE; seq 100000 | head -n 1)
```

```output
1
seq: write error: Broken pipe
```

The result is still correct: `head` got everything it wanted. Other programs word it a little
differently: `sort: write failed: 'standard output': Broken pipe`. Python ignores the signal by itself,
so its programs end with `BrokenPipeError: [Errno 32] Broken pipe`.

If the message is in the way, let the reader read to the end. `sed -n 1p` prints the first line too, but
goes on reading:

```run
(trap '' PIPE; seq 100000 | sed -n 1p)
```

```output
1
```

`2> /dev/null` after the first command hides the message, together with all its other errors.

## A script fails with 141

`set -o pipefail` makes a pipeline fail when any part of it fails, and stopping early counts as failing.
The usual surprise is `grep -q`, which stops at the first match:

```run
cat > check.sh <<'END'
#!/bin/bash
set -o pipefail
seq 100000 | grep -q 5
echo "status: $?"
seq 100000 | grep 5 > /dev/null
echo "status: $?"
END
bash check.sh
```

```output
status: 141
status: 0
```

The number was found both times. Without `-q`, `grep` reads everything and nobody is cut off. It depends
on the amount of data: with a few lines, the writer has usually finished before the reader is gone. Such
a script can work for months and then fail.

## With ssh

```
client_loop: send disconnect: Broken pipe
```

Here the pipe is the connection to the server, and it's gone: the laptop was asleep, the network
changed, the server restarted, or a router dropped a connection on which nothing had happened for a
while. Older versions say `packet_write_wait: Connection to … port 22: Broken pipe`.

For the last case, let `ssh` send a sign of life every minute. In `~/.ssh/config` on your own computer:

```
Host *
    ServerAliveInterval 60
```

What was running in that terminal has probably ended with it. Start long jobs with `nohup`, or inside
`tmux` or `screen`, so that they survive a lost connection.
