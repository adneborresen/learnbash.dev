---
id: a-locked-folder
title: A locked folder
module: users-permissions
concept: "What r, w and x mean for a folder"
introduces: [folder permissions]
reuses: [chmod octal, chmod, permissions, "ls -l", cat, cp]
check: state
---

## Story

You are preparing the summer catalogue in `~/catalogue`. On Friday Viktor helped you. He had just
learned about `chmod` and its numbers, and he tidied up the permissions of your three folders. Now each
folder is broken, and each in its own way:

- **`texts`** shows you the names of its files, but you can't open a single one.
- **`prices`** doesn't even show you the names. Yet `cat ~/catalogue/prices/garden.txt` works.
- **`photos`** lets you look at everything, but you can't add or delete a photo.

## Goal

Make all three folders work again for **you**, their owner: you can see the names of the files in them,
open the files, and add and delete files.

- The group and all others get nothing in these folders, as before.
- Viktor didn't touch the files inside. Keep them all, with the permissions they have. To try out
  deleting, make a copy of a photo and delete the copy.

Try out what works and what doesn't before you change anything, and compare it with `ls -l ~/catalogue`.

## Hint 1

The files are fine, so the reason must be on the way to them. Folders have the same nine permissions,
but the letters mean something else for a folder. In `ls -l ~/catalogue`, look at the owner's three
letters: each of the three folders has two of them and lacks one. Which one is it?

## Hint 2

For a folder, `r` lets you list the names in it. `w` lets you add, rename and delete names. `x` lets you
go in and reach what is inside.

`chmod` changes folders just like files. You can add the missing letter to each folder with `u+` and the
letter, or give all three the same number. You want `rwx` for yourself and nothing for anybody else.

## Hint 3

```sh
cd ~/catalogue
chmod 700 texts prices photos
```

Or one by one, beginning with `chmod u+x texts`. Then try again what didn't work before.

## Explanation

A folder is a list of names. Its permissions say what you can do with that list:

| Letter | For a file | For a folder | Without it |
|---|---|---|---|
| `r` | read it | list the names in it | `ls: cannot open directory` (that was `prices`) |
| `w` | change it | add, rename and delete names (only together with `x`) | `cannot create`, `cannot remove` (that was `photos`) |
| `x` | run it | go in, and reach what's inside | nothing inside can be opened (that was `texts`) |

`x` is the one that surprises people. Viktor had given `texts` the number 600, which is right for a
private file. For a folder it means: you may read the list of names, but not follow any of them. So
`ls -l` could print the names and nothing else about them:

```
ls: cannot access '/home/learner/catalogue/texts/tents.txt': Permission denied
-????????? ? ? ? ?            ? tents.txt
```

A folder nearly always needs `x` where it has `r`. That's why the numbers for folders are other ones
than for files:

| Who should get in | Folder | Files inside |
|---|---|---|
| only you | `700` | `600` |
| you and your group | `750` | `640` |
| everybody, but only you make changes | `755` | `644` |

Two things follow from this:

- **Deleting a file changes the folder, not the file.** In `photos` you couldn't delete a photo that was
  yours and that you were allowed to change. The other way round, where you have `w` and `x` on a
  folder, you can delete a file that you may not even read. `rm` only asks you first. (`/tmp` is an
  exception: the `t` at the end of its permissions keeps people from deleting each other's files.)
- **Every folder on the way counts.** To open `~/catalogue/texts/tents.txt`, you need `x` on `/`,
  `/home`, `/home/learner`, `catalogue` and `texts`. When a file looks right and you still get
  "Permission denied", go up the path with `ls -ld FOLDER`. The `-d` shows the folder itself instead of
  its contents.

The usual mistakes are `chmod 777`, which lets every user of the machine delete your files, and
`chmod -R 700 catalogue`. `-R` changes everything inside as well, so all your texts and photos would
become "programs". When you do need `-R`, write `chmod -R u+rwX`: the capital `X` means "`x`, but only
for folders and for files that already have one".
