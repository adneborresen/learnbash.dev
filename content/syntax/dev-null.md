---
title: "Throw output away: `/dev/null`"
description: Hide a command's output or its error messages by sending them to a file that keeps nothing.
category: Input and output
keywords: [hide output, silence command, suppress errors, discard output, "> /dev/null 2>&1", quiet, no output]
related: [syntax/redirect-errors, syntax/redirect-output, syntax/exit-status, commands/crontab, syntax/redirect-input]
exercises: [throw-it-away, quiet-night-job]
setup: |
  cat > nightly.sh <<'EOF'
  #!/bin/bash
  echo "copied 12 files"
  echo "error: sofa.jpg is damaged" >&2
  EOF
  chmod +x nightly.sh
---

## Hide what a command prints

Everything sent to `/dev/null` is gone. Which part you send there is up to you:

| Written | Hides |
|---|---|
| `command > /dev/null` | the normal output; errors stay visible |
| `command 2> /dev/null` | the errors; results stay visible |
| `command > /dev/null 2>&1` | both |
| `command &> /dev/null` | both (Bash only) |

```run
./nightly.sh > /dev/null
./nightly.sh 2> /dev/null
./nightly.sh > /dev/null 2>&1
```

```output
error: sofa.jpg is damaged
copied 12 files
```

The first line is the usual choice for a cron job: it's silent as long as all is well. When something goes wrong,
cron still mails you the error messages, if the machine can send mail.

## Only the answer counts

The exit status isn't output, so it survives. That's how you ask "does this work?" without seeing the details:

```run
if command -v git > /dev/null 2>&1; then
  echo "git is installed"
else
  echo "git is missing"
fi
```

```output
git is missing
```

Look for an option first: `grep -q` and `cmp -s`, for example, print nothing by themselves.

## An empty input

Reading from `/dev/null` gives nothing and doesn't wait. A command that would ask the keyboard, or eat the
input of the loop around it, finds an end at once:

```run
wc -l < /dev/null
```

```output
0
```

A typical case is `ssh "$server" uptime < /dev/null` in a `while read` loop.

## What it is

```run
ls -l /dev/null
```

```output
crw-rw-rw- 1 root root 1, 3 … /dev/null
```

The `c` at the start marks a device, not a normal file. It takes no space, however much you send there, and it
exists on every Linux and macOS system.

## Usual mistakes

- **Hiding errors to get rid of them.** The problem is still there, and now nobody can see it. Send errors to a
  file (`2> errors.txt`) when you don't want them on the screen.
- **`2>&1 > /dev/null`** hides only the normal output. The order matters: first `> /dev/null`, then `2>&1`.
- **`find / -name x 2> /dev/null`** hides `Permission denied`, which is the point. It also hides that you mistyped
  a folder.
- **`mv file /dev/null`** as root can replace the device with a normal file. To delete a file, use `rm`.
