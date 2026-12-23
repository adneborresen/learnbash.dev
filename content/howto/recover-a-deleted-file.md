---
title: How can I get back a deleted file?
description: "What to do after a wrong rm: the one case in which Linux itself still has the file, and the places where a copy may be."
category: Files and folders
keywords: [undelete, undo rm, restore deleted file, recover file linux, accidentally deleted, rm by mistake, recycle bin, trash, /proc fd]
related: [guides/backups, commands/lsof, commands/rm, howto/newest-file]
exercises: [who-has-the-file, deleted-but-full, one-file-from-the-archive]
setup: |
  printf '1007;desk lamp\n1008;bookend\n1009;shelf\n' > orders.csv
---

`rm` deletes at once. There is no recycle bin and no undo, and usually only a copy helps. There is one exception:
while a program still has the file open, Linux keeps its contents. So close nothing, don't restart, and look:

```sh
sudo lsof +L1 | grep orders.csv
sudo cp /proc/PID/fd/NUMBER orders.csv
```

`lsof +L1` lists the deleted files that are still open. Put in the number from the column `PID`, and the one in front of
the letter in the column `FD`. Without `sudo`, you see only your own programs. The new file belongs to root; give it back
to yourself with `sudo chown "$USER" orders.csv`.

## A program still has the file open

This is typical for logs, for databases, and for a file that somebody is following with `tail -f`:

```run
tail -f orders.csv > /dev/null &
sleep 1; rm orders.csv
cat orders.csv
lsof +L1
```

```output
[1] …
cat: orders.csv: No such file or directory
COMMAND PID    USER FD   TYPE DEVICE SIZE/OFF NLINK NODE NAME
tail    … learner 3r   REG    …       39     0 … /home/learner/orders.csv (deleted)
```

Here `FD` is `3r`, so the number is 3. `lsof -t` prints only the process ID. With a single line in the list, that saves
typing it:

```run
pid=$(lsof -t +L1)
cp "/proc/$pid/fd/3" orders.csv
cat orders.csv
```

```output
1007;desk lamp
1008;bookend
1009;shelf
```

The file is back. The program doesn't know that and goes on with the deleted one. So restart it now.

- **Without `lsof`**, `sudo find /proc/[0-9]*/fd -lname '*(deleted)' 2> /dev/null` prints the paths to copy from.
- **You deleted a script that is still running:** Bash keeps it open as `/proc/PID/fd/255`. For any other program,
  `/proc/PID/exe` is its file.
- **A file that was overwritten**, with `>` or `cp`, can't be brought back like this. The program sees the new contents too.

## Where a copy may be

- **An editor that still shows the file.** Save it there again.
- **The backup**, or a snapshot of the disk or the server. Restore into another folder, compare, and then copy what you
  need.
- **Git**: `git restore orders.csv` brings back the last version that was committed or staged.
- **The trash**, if you deleted it in a file manager and not with `rm`: `~/.local/share/Trash/files`.
- **An editor's copy**: `ls -A` shows names such as `orders.csv~`, `.orders.csv.swp` or `orders.csv.bak`.
- **Another machine**, an e-mail, a colleague. Cloud folders often have a trash of their own, on their website.

## Without any copy

The contents may still be on the disk until something new is written there. Programs like PhotoRec (package `testdisk`)
search a disk for them. Be prepared for little: names and folders are lost, and an SSD usually wipes free space soon.

If the files are worth it, stop using that disk **now**, switch the machine off, and start it from a USB stick. Save
what you find to another disk. For something valuable, ask a recovery company before you try anything.

## Next time

- [Make backups](/guides/backups/), and try once to restore one.
- Look first: `ls *.csv`, then `rm *.csv`. `rm -I` asks before it deletes more than three files.
- The package `trash-cli` has `trash-put`, which moves files to the trash instead of deleting them.
