---
title: "Text file busy"
description: A program can't be overwritten while it runs, or started while something still writes to it. How to replace it safely.
category: Files and permissions
keywords: ["cp: cannot create regular file: Text file busy", ETXTBSY, "bad interpreter: Text file busy", "text file is busy", "replace running program", "overwrite running binary", "update program while running", "curl: Failed to open the file: Text file busy"]
related: [commands/mv, commands/lsof, errors/device-or-resource-busy, commands/install, commands/kill]
exercises: [who-has-the-file]
setup: |
  cp "$(command -v busybox-extras)" httpd
  cp httpd httpd-new
---

## What it means

The name is misleading. "Text" is an old word for the instructions of a program, and it's nearly always about a program,
not about a text. While it runs, Linux doesn't let anybody write to its file. Here `httpd`, a small web server, is running
and should be replaced by a newer version:

```run
./httpd -f -p 9000 &
sleep 1
cp httpd-new httpd
```

```output
[1] …
cp: cannot create regular file 'httpd': Text file busy
```

Nothing was changed. The old version is complete, and still running.

## Replace it without stopping it

`cp` writes into the existing file. `mv` doesn't: it puts another file under the same name, and that's allowed. So copy
the new version next to the old one first, then rename it:

```run
cp httpd-new httpd.tmp
mv httpd.tmp httpd
cmp httpd httpd-new && echo "replaced"
```

```output
replaced
```

Both files have to be in the same folder, or at least on the same disk. Then the change happens in one step, and
whoever starts the program in this moment gets either the old or the new one, never half a file.

`install httpd-new httpd` and `cp --remove-destination httpd-new httpd` work too: they delete the old file before they write
the new one.

## The old version keeps running

A program that has been started doesn't notice that its file was replaced. It runs on with the old one, which exists
without a name until the program ends:

```run
ls -l /proc/$!/exe | grep -o '/proc.*'
```

```output
/proc/…/exe -> /home/learner/httpd (deleted)
```

Restart it to use the new version:

```run
kill $!
sleep 1
./httpd -f -p 9000 &
```

```output
...
[1] …
```

For a service, that's `sudo systemctl restart shop`.

## Which program is it?

If you don't know who uses the file, `lsof` tells you. `txt` in the column `FD` means that it's being run:

```run
lsof httpd
```

```output
COMMAND PID    USER  FD   TYPE DEVICE SIZE/OFF NODE NAME
httpd   …   learner txt    REG    …            httpd
```

Put `sudo` in front if nothing appears: it may be another user's program.

## A script that you've just written

The other way round, a file can't be started while something has it open for writing. This happens when a script creates
another one and starts it too early:

```run
{
  echo '#!/bin/bash'
  echo 'echo "backup done"'
  chmod +x backup.sh
  ./backup.sh
} > backup.sh
```

```output
-bash: ./backup.sh: /bin/bash: bad interpreter: Text file busy
```

`backup.sh` is open until the closing bracket. Start it after that:

```run
{
  echo '#!/bin/bash'
  echo 'echo "backup done"'
} > backup.sh
chmod +x backup.sh
./backup.sh
```

```output
backup done
```

If it's another program that keeps the file open, such as an editor, a sync tool or a shared folder of a virtual machine,
`lsof backup.sh` names it. `bash backup.sh` works meanwhile, because then Bash only reads the file.

## Running scripts aren't protected

For a script, the program that runs is Bash. The script itself is only a file that Bash reads bit by bit, and Linux allows
changes to it. That's worse than an error message: Bash goes on reading at the same place in the changed file, and may
execute half a line. Replace a script that could be running with `mv` as well.

## Usual mistakes

- **`kill -9`, only to copy a file.** With `mv` you don't have to stop anything.
- **`curl -o httpd https://…`** onto a running program. Download it under another name, check it, then use `mv`.
- **Forgetting the permissions.** A new file may not be executable: `chmod +x httpd.tmp` before `mv`.
