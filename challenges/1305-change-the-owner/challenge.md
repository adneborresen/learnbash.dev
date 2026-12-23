---
id: change-the-owner
title: Change the owner
module: users-permissions
concept: "Giving files to another user and group with chown"
introduces: [chown]
reuses: [sudo, permissions, "ls -l", id, folder permissions]
check: state
---

## Story

Ikram draws the labels for the shop's own jams and teas. Last night her drawings were moved to this
computer, into `/srv/labels`. The copying was done with `sudo`, so everything there belongs to `root`
now. This morning Ikram can't save anything. The label printer stands still as well: its program may
only read the drawings as a member of the group `printing`.

## Goal

Everything in `/srv/labels` belongs to the user `ikram` **and** to the group `printing`: the folder
itself, the folders in it, and every file.

- The permissions and the contents stay as they are.
- `/srv/invoices`, right beside it, still belongs to `root`.

You can use `sudo`. Have a look with `sudo ls -l /srv/labels` before and after.

## Hint 1

The permissions are right: the owner may read and write, the group may read, others nothing. Only the
two names in `ls -l` are wrong. There is a command that changes them. Only root may give files away, so
it needs `sudo`.

## Hint 2

The command is `chown`, for "change owner". It takes the new owner and the new group as one word with a
colon between them, `USER:GROUP`, and then the file or folder. Like this it changes just that one. With
`-R` it also changes everything inside.

## Hint 3

```sh
sudo chown -R ikram:printing /srv/labels
```

Then check that nothing was left out, in the folders inside too: `sudo ls -lR /srv/labels`.

## Explanation

Every file has an owner and a group. **`chown`** changes them:

| Written | What changes |
|---|---|
| `chown ikram FILE` | only the owner |
| `chown ikram:printing FILE` | the owner and the group |
| `chown :printing FILE` | only the group |
| `chown ikram: FILE` | the owner, and the group becomes Ikram's own main group |

Both halves mattered here. The owner's permissions, `rw-`, let Ikram work on her drawings. The group's
permissions, `r--`, let the printer read them. With `chown ikram` alone, she could have saved her
drawings again, but the printer would go on waiting.

`chown` nearly always needs `sudo`. You can't give away your own files either, because then you could
leave others your mistakes, or fill up space that counts as theirs. (What an owner may do without
`sudo`: change the group to another one that they are in themselves.)

**`-R`** works through a whole folder, the folder itself included. `chown -R … /srv/labels/*` is not
quite the same: the `*` leaves out the folder itself and all files whose names begin with a dot, such as
`.colours`. And here it finds nothing at all. Your own shell looks for matching names before `sudo`
starts, and you may not look into this folder.

The usual mistakes:

- **`chmod 777`, because the owner is the wrong one.** Then it works for Ikram, for the printer, and for
  everybody else. First ask who the file should belong to. Often the permissions are fine already.
- **A folder too high.** `sudo chown -R … /srv` or even `/` can't be undone, because nothing remembers
  who owned what. Read the path twice before you press Enter.
- **Two words instead of one.** In `chown ikram printing FILE`, `printing` is taken for a file.

It's always worth asking how the files came to have the wrong owner. What you create with `sudo` belongs
to root, so the next copy made that way will need `chown` again.
