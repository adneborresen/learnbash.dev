---
id: the-default-permissions
title: The default permissions
module: users-permissions
concept: "Which permissions new files and folders get"
introduces: [umask]
reuses: [chmod octal, folder permissions, permissions, "#!", "mkdir -p", "$1"]
check: state
edit: [save-applications.sh]
---

## Story

The shop is looking for a second driver, and applications arrive by mail.
`./save-applications.sh friday` turns the mails in `~/mailbox` into plain text files, one for each
person, in `~/applications/friday`. There are addresses in them, dates of birth, and what people earn
now. And every user of this computer can read them.

On Thursday, Jelena noticed that and closed everything with `chmod`. This morning's files are open
again. Now she'd have to think of it every single day.

## Goal

Change `~/save-applications.sh` so that everything it creates is closed **from the first moment on**:

- new folders are `drwx------`,
- new files are `-rw-------`.

Apart from that it does the same as before. The script also runs at night, when another program starts
it. So a setting in your own terminal isn't enough. Leave `~/plain-text.sh` alone.

Try it with `./save-applications.sh saturday`, and look at the result with `ls -lR ~/applications`.

## Hint 1

You could add a `chmod` for the folder and one for the files. But for a moment each file would exist
with the wrong permissions, and the next `mkdir` in this script would need another `chmod`. Where do the
permissions of a new file come from in the first place? There is a setting for it, and a script can
change it for everything that it creates.

## Hint 2

The setting is called `umask`. It's a number like the one for `chmod`, but the other way round: it says
which permissions are **taken away** from new files and folders. Usually it's 022, which takes writing
from the group and from the others.

Here, the group and the others should lose everything: read, write and execute.

## Hint 3

Put this line near the top of the script, before anything is created:

```sh
umask 077
```

Nothing is taken from you, and all of 4 + 2 + 1 is taken from the group and from the others.

## Explanation

A program that creates a file asks for generous permissions: `rw-rw-rw-` for a file, `rwxrwxrwx` for a
folder. The **umask** takes something away from that before the file exists. Its three digits stand for
the owner, the group and the others, with the same numbers as for `chmod`: 4 is read, 2 is write, 1 is
execute.

| `umask` | takes away | New file | New folder |
|---|---|---|---|
| `022` (the usual one) | writing, from group and others | `-rw-r--r--` | `drwxr-xr-x` |
| `027` | that, and everything from others | `-rw-r-----` | `drwxr-x---` |
| `077` | everything from group and others | `-rw-------` | `drwx------` |

So one line at the top of the script takes care of all files and folders that it creates, also of those
that somebody adds to the script next year.

Why not `chmod` at the end? Because of the time before. First the file is there, open to everybody, and
then it gets closed. On a slow day that can take seconds, and if the script stops in between, the file
stays open. Whoever has opened it by then can go on reading it, even after the `chmod`.

A few things to know:

- **`umask` alone** prints the current value, with a 0 in front that changes nothing: `0022`.
- **It only counts for new files.** Files that exist keep their permissions. If `>` writes to a file
  that is already there, its permissions stay as well.
- **It belongs to the running shell** and to everything started from it. The `umask 077` in the script
  ends with the script, and your terminal doesn't notice it. For all your terminals, put the line into
  `~/.bashrc`.
- **It can't add anything.** An editor or `>` never asks for an `x`, so the new file doesn't get one,
  whatever the umask is. That's why a new script always needs `chmod u+x`.

The usual mistake is to write the permissions you want to have. `umask 600` takes reading and writing
away from **you** and leaves them to everybody else.
