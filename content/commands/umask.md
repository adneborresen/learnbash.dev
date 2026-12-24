---
title: umask
description: Shows or sets which permissions new files and folders do not get.
category: Shell built-ins
keywords: [default permissions, permissions of new files, "022", "077", private files]
usage: umask [-S] [MODE]
options:
  - flags: ["-S"]
    text: Show the permissions that new folders get, in letters, instead of the ones taken away.
  - flags: ["-p"]
    text: Show the current value as a command that sets it again.
related: [commands/chmod, guides/permissions, commands/ls, guides/startup-files, commands/setfacl]
exercises: [the-default-permissions]
---

## What new files are allowed

```run
umask
touch report.txt; mkdir reports
ls -ld report.txt reports | cut -d ' ' -f 1
```

```output
0022
-rw-r--r--
drwxr-xr-x
```

The umask lists what is **taken away** from new files. Programs ask for 666 for files (read and write for
everybody) and 777 for folders. With a umask of 022, the write permission (2) for the group and for all others
is removed:

| umask | New file | New folder | Meaning |
|---|---|---|---|
| 022 | 644 `rw-r--r--` | 755 `rwxr-xr-x` | everybody may read, only you may change |
| 002 | 664 `rw-rw-r--` | 775 `rwxrwxr-x` | your group may change it too |
| 027 | 640 `rw-r-----` | 750 `rwxr-x---` | your group may read, others nothing |
| 077 | 600 `rw-------` | 700 `rwx------` | only you |

The 0 in front adds nothing: 0022 and 022 are the same.

On Debian and Ubuntu you'll probably see `0002`. Every user has a group of their own there, with nobody else in it, so the write
permission for the group gives nothing away.

## Make new files private

```run
umask 077
echo "db password" > secret.txt
ls -l secret.txt report.txt | cut -d ' ' -f 1
```

```output
-rw-r--r--
-rw-------
```

`ls` sorts by name: the first line is `report.txt`, which existed already. The umask only counts when a file
is created. Change existing files with `chmod`.

To have it for one command only, use a subshell. The first line here goes back to the usual value:

```run
umask 022
(umask 077; echo "api key" > key.txt)
umask
ls -l key.txt | cut -d ' ' -f 1
```

```output
0022
-rw-------
```

That's safer than creating the file and then using `chmod 600`: in the moment between, others could have read
it.

## In letters

With letters you say what is **allowed**, the other way round:

```run
umask -S
umask u=rwx,g=rx,o=
umask
```

```output
u=rwx,g=rx,o=rx
0027
```

## Keep it

A umask lasts until the shell ends, and programs you start inherit it. For every new terminal, put the line
`umask 027` into `~/.bashrc`. Services and cron jobs don't read that file; set it in the script itself.

## Usual mistakes

- **Reading it as the permission itself.** `umask 644` takes away reading and writing from you. You want
  `umask 022`.
- **New files aren't executable, whatever the umask.** It can only take away, and programs don't ask for `x`
  on files. Use `chmod +x`.
- **A folder where the group should always write** needs more than a umask, because everybody has their own.
  See [permissions](/guides/permissions/).
