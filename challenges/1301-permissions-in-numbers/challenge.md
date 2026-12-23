---
id: permissions-in-numbers
title: Permissions in numbers
module: users-permissions
concept: "Setting all permissions at once with a three-digit number"
introduces: [chmod octal]
reuses: [chmod, permissions, "ls -l", "*"]
check: state
other_ways:
  letters-with-equals: "With `=` instead of `+`, letters set everything as well, whatever was there before: `u=rw` for the owner, `g=r` for the group, and nothing after `o=` for the others."
---

## Story

`~/wages` has a list for each month: who worked how many hours, and what they were paid. The lists come
from three different computers, and each computer had its own idea of permissions. Some can be read by
every user of this machine. Teresa and Dmitri in accounting, the members of the group `accounts`, can't
open the one for March.

## Goal

Give the files in `~/wages` exactly these permissions, whatever they have now:

| File | Permissions | What it means |
|---|---|---|
| the eight lists, `2026-….csv` | `-rw-r-----` | you read and change them, the group reads them, nobody else does anything |
| the script `total.sh` | `-rwxr-x---` | the same, but you and the group can also run it |

Look at `ls -l ~/wages` first. The files already belong to you and to the group `accounts`. Leave that
and their contents as they are.

## Hint 1

With letters, as in `chmod u+x`, you'd have to look at each list and add what's missing or take away
what's too much. They all start from something else. But `chmod` also accepts a number, which sets all
nine permissions at once.

## Hint 2

The number has three digits: one for the owner, one for the group, one for the others. Each digit is a
sum: **4** for read, **2** for write, **1** for execute, and 0 for nothing at all.

For the lists, the owner's `rw-` is 4 + 2 = 6. Work out the digits for the group, `r--`, and for the
others, `---`, in the same way.

## Hint 3

For the lists:

```sh
chmod 640 ~/wages/*.csv
```

`total.sh` needs another number. Its `rwx` is 4 + 2 + 1, its `r-x` is 4 + 1, and `---` is 0 again.

## Explanation

`chmod` understands two languages. With **letters** you change something about the permissions a file
has: `u+x` adds one, and the rest stays. With a **number** you set all of them, and it doesn't matter
what was there before. That's why one command was enough for eight files that were all different.

Each digit stands for one group of three letters, and it's the sum of what is allowed: read is 4, write
is 2, execute is 1.

| Digit | Sum | Letters |
|---|---|---|
| 7 | 4 + 2 + 1 | `rwx` |
| 6 | 4 + 2 | `rw-` |
| 5 | 4 + 1 | `r-x` |
| 4 | 4 | `r--` |
| 0 | nothing | `---` |

The first digit is for the owner, the second for the group, the third for everybody else. So `640` is
`rw-`, `r--`, `---`. You will meet the same few numbers again and again:

| Number | Letters | Good for |
|---|---|---|
| `644` | `rw-r--r--` | ordinary files that anybody may read |
| `640` | `rw-r-----` | files for you and your group |
| `600` | `rw-------` | private files, passwords, keys |
| `755` | `rwxr-xr-x` | programs that anybody may run |
| `750` | `rwxr-x---` | programs for you and your group |

`ls -l` always shows the letters. To see a file's number, use `stat -c '%a %n' ~/wages/*`.

The usual mistakes:

- **One number for everything.** `chmod 640 ~/wages/*` also takes the `x` from the script, and
  `chmod 750 ~/wages/*` turns every list into a "program".
- **A digit too few.** `chmod 64 file` means `064`: nothing for you, reading and writing for the
  group, and reading for everybody else.
- **`chmod 777`**, because it makes every "Permission denied" go away. It lets every user and every
  program on the machine change the file. Work out which permission is missing, and for whom.

Letters are better when only one thing should change and the rest should stay, as in
`chmod u+x script.sh`. Numbers are better when you know how the result should look.
