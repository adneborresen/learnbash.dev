---
title: 30 Bash and Linux interview questions
description: Thirty questions that really come up in interviews for work with Linux, with short and correct answers you can try out.
category: Work on servers
keywords: [linux interview questions, bash interview questions, devops interview, sysadmin interview, shell scripting questions and answers, job interview]
related: [guides/pitfalls, guides/permissions, guides/processes-and-signals, guides/server-is-slow, guides/cheat-sheet, guides/classic-exercises]
exercises: [incident-handover, shared-project, runaway-service, go-live]
setup: |
  printf 'pear\nfig\npear\napple\npear\nfig\n' > fruit.txt
  printf 'first\n' > original.txt
---

Good interviewers don't want definitions learnt by heart. They want to see how you think and whether
you've done it. So answer in one or two sentences, then give an example from your own work. If you
don't know something, say how you'd find out.

## Shell basics

**1. What's the difference between a terminal and a shell?** The terminal is the window that shows
text and passes on keys. The shell, for example Bash, is the program inside it that reads commands
and starts others.

**2. What happens when you type `ls -l *.txt` and press Enter?** Bash replaces `*.txt` by the
matching file names, finds `ls` (an alias, a function, a built-in or a file in the `PATH`), starts
it as a new process with those names as arguments, waits, and keeps its exit status in `$?`. `ls`
never sees the star.

**3. What's the difference between `'…'` and `"…"`?** Nothing is special in single quotes. In double
quotes, `$name`, `$(…)` and the backslash still work.

```run
city=Oslo
echo '$city' "$city"
```

```output
$city Oslo
```

**4. What do `>`, `>>`, `2>` and `2>&1` do?** `>` writes the output to a file and replaces it, `>>`
adds to it, `2>` does it for error messages, and `2>&1` sends errors to the same place as the
output. The last one comes after the file: `cmd > all.log 2>&1`.

**5. What's an exit status?** A number from 0 to 255 that each command leaves behind. 0 is success,
everything else a kind of failure. `$?` holds the last one, and `if`, `&&` and `||` look at it.

**6. What's the difference between `a; b`, `a && b`, `a || b` and `a & b`?** `b` runs always; only
if `a` succeeded; only if `a` failed; at the same time as `a`.

**7. How do you find the most frequent lines in a file?**

```run
sort fruit.txt | uniq -c | sort -rn | head -n 2
```

```output
      3 pear
      2 fig
```

`uniq` only sees neighbouring lines, which is why the first `sort` is needed.

## Files and permissions

**8. What does `chmod 640 file` do?** The owner may read and write, the group may read, others may
do nothing. Read is 4, write 2, execute 1.

**9. What does `x` mean for a folder?** You may enter it and reach what's inside. `r` only lets you
list the names. Whether a file can be deleted depends on `w` and `x` of its folder, not on the file.

**10. What's the difference between a hard link and a symbolic link?** A hard link is a second name
for the same file: same inode, and the data stays until the last name is gone. A symbolic link is a
small file with a path in it. It breaks when the target is moved, but it can point to a folder or to
another disk.

```run
ln original.txt hard.txt
ln -s original.txt soft.txt
rm original.txt
cat hard.txt
cat soft.txt
```

```output
first
cat: soft.txt: No such file or directory
```

**11. What's an inode?** The record of a file: owner, permissions, times, size and where the data
is. Everything except the name, which is in the folder. A disk can run out of inodes and refuse new
files although there's space: `df -i`.

**12. What are setuid, setgid and the sticky bit?** setuid on a program: it runs with the rights of
its owner, as `passwd` does. setgid on a folder: new files get the folder's group. Sticky bit on a
folder such as `/tmp`: people can delete only their own files.

**13. How do you find all files over 100 MB changed in the last week?**
`find / -xdev -type f -size +100M -mtime -7`. `-xdev` stays on one file system, so it doesn't search
`/proc` or network drives.

**14. `df` says the disk is full, `du` finds much less. Why?** A deleted file is still open in some
process, so its space isn't free. `lsof +L1` shows it, and restarting that process helps. See [disk
full](/guides/disk-full/).

## Scripts

**15. What does `set -euo pipefail` do?** `-e` ends the script when a command fails, `-u` when a
variable isn't set, and `pipefail` makes a pipeline fail when any part of it does. `-e` doesn't
apply to commands that are tested, for example after `if` or before `||`, nor inside functions
called there.

**16. Why should you write `"$file"` with quotes?** Otherwise the value is split at spaces and `*`
in it is expanded. `rm $file` with `file="old report.txt"` tries to delete two files.

**17. What's the difference between `$*` and `$@`?** Only in quotes: `"$@"` gives each argument as a
word of its own, `"$*"` joins them all into one.

```run
set -- "desk lamp" tray
printf '<%s>' "$@"; echo
printf '<%s>' "$*"; echo
```

```output
<desk lamp><tray>
<desk lamp tray>
```

**18. How do you read a file line by line?** `while IFS= read -r line; do …; done < file`. `IFS=`
keeps spaces at the ends, `-r` keeps backslashes. Not `for line in $(cat file)`: that loops over
words.

**19. `count` is still 0 after `cat f | while read -r x; do count=$((count+1)); done`. Why?** The
loop is part of a pipeline and runs in a subshell. Its variables are gone when it ends. Use
`done < f`, or `done < <(command)`.

**20. What's the difference between `[ ]` and `[[ ]]`?** `[` is an ordinary command and works in
every shell. `[[ ]]` is part of Bash: values aren't split, and it knows patterns, `=~`, `&&` and
`<`.

**21. How do you make sure that a temporary file is removed, also after an error?** `tmp=$(mktemp)`
and `trap 'rm -f "$tmp"' EXIT`. The trap runs whenever the script ends, except after `kill -9`.

**22. What does "idempotent" mean for a script?** Running it twice has the same result as running it
once. `mkdir -p` instead of `mkdir`, `ln -sfn` instead of `ln -s`, and look before you add a line to
a file.

## Processes

**23. What's the difference between `kill` and `kill -9`?** `kill` sends TERM, which asks the
process to stop, and it can clean up. `kill -9` sends KILL: the kernel removes the process, and
nothing is saved. Try the first one first.

**24. What's a zombie process?** One that has ended, but whose parent hasn't asked for its exit
status. It uses only an entry in the process table. It can't be killed: the parent has to deal with
it, or has to go.

**25. What does the load average tell you?** How many processes on average were running, waiting for
a processor, or waiting for a disk, in the last 1, 5 and 15 minutes. Compare it with the number of
processors (`nproc`): 4 is a lot for one and little for sixteen.

**26. How do you keep a program running after you log out?** For once: `tmux`, or `nohup cmd &`. For
always: a systemd service, which also starts it after a reboot or a crash.

## Servers and network

**27. How do you find out which process uses port 8080?** `sudo ss -ltnp 'sport = :8080'`, or
`sudo lsof -i :8080`.

**28. A website is down. What do you do?** From the outside in. `curl -v` shows whether it's the
name, the connection, the certificate or the application. Then on the server: is the service
running, what does its log say, is the disk full, what changed last? See the
[checklist](/guides/website-is-down/).

**29. A script works in your terminal and not in cron. Why?** cron has a short `PATH`, starts in the
home folder, doesn't read `~/.bashrc` and uses `sh`. Use full paths, set what you need in the
script, and send the output to a log.

**30. How does the login with an SSH key work?** Your public key is in `~/.ssh/authorized_keys` on
the server. When you connect, your computer signs something with the private key, and the server
checks the signature with the public one. The private key never leaves your computer.

## Tasks they give you

Often you get a terminal instead of a question. Say aloud what you're doing and why, look before you
change something, and check the result. The usual ones:

- Count the requests for each address in a log. (Question 7, with `awk '{ print $1 }'` in front.)
- Rename all `.jpeg` files to `.jpg`: a loop with `${f%.jpeg}.jpg`.
- Write a script that deletes logs older than 30 days, with `-n` to show them first.
- A service doesn't start: find out why.

The [practice exercises](/practice/) are of this kind, and each checks your result.
