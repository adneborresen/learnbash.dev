---
title: setfacl
description: Gives one more user or group access to a file, without changing its owner or group. getfacl shows who has access.
category: Permissions and users
keywords: [acl, getfacl, access control list, give another user access, permission for one user, several groups one folder, plus sign in ls -l, "#effective", default acl, "Operation not supported", "setfacl command not found", copy acl]
usage: setfacl [OPTION]... FILE...
options:
  - flags: ["-m", "--modify"]
    arg: ENTRIES
    text: Add or change entries, such as u:mia:rw for the user mia or g:accounts:r for a group. All others stay.
  - flags: ["-x", "--remove"]
    arg: ENTRIES
    text: Remove the entries of these users or groups, such as u:mia. Written without the permissions.
  - flags: ["-b", "--remove-all"]
    text: Remove the whole list. The ordinary permissions are left.
  - flags: ["-d", "--default"]
    text: Change the default list of a folder, which new files in it get.
  - flags: ["-k", "--remove-default"]
    text: Remove the default list of a folder.
  - flags: ["-R", "--recursive"]
    text: Change folders and everything inside them.
  - flags: ["--set-file"]
    arg: FILE
    text: Replace the list by the one in this file, in the form that getfacl prints. A dash reads it from a pipe.
  - flags: ["--restore"]
    arg: FILE
    text: Give back the lists, permissions and owners that getfacl -R saved in this file.
related: [commands/chmod, guides/permissions, commands/chgrp, commands/usermod, commands/umask, errors/permission-denied, guides/share-folders]
exercises: []
---

A file has one owner and one group. An access control list (ACL) adds more names: `mia` may write, the group `accounts` may
read, and everything else stays as it was.

The practice machine on this site has no ACL tools. The output comes from Ubuntu 24.04, and 26.04 gives the same. If the commands are
missing, install the package `acl`.

## Give one more person access

`prices.csv` belongs to Ada, and Mia can't read it. Ada adds her:

```
$ ls -l prices.csv
-rw-r----- 1 ada ada 16 Dec  1 09:00 prices.csv
$ setfacl -m u:mia:rw prices.csv
$ getfacl prices.csv
# file: prices.csv
# owner: ada
# group: ada
user::rw-
user:mia:rw-
group::r--
mask::rw-
other::---
```

`-m` means modify. `u:mia:rw` is a user, the name and the permissions. For a group it's `g:accounts:r`. Commas join several entries:
`setfacl -m u:mia:rw,g:accounts:r prices.csv`. Only the owner of a file, and root, may do this. Others see "Operation not permitted".

In `ls -l`, a `+` after the permissions says that there's a list: `-rw-rw----+`. Only `getfacl` shows what is in it. (On Ubuntu 26.04,
`ls` also prints a `+` for files with other extra data, such as those that Samba writes.)

**Do you need it?** If the same people work together all the time, make a group and a [team
folder](/guides/permissions/#a-folder-for-a-team). An ACL is for the exception: one more person, or a second group with
other rights.

## The mask: why chmod changes the list

With a list, the middle three letters of `ls -l` aren't the group's permissions any more. They show the *mask*, the most that the added
names and the group can get. `chmod` changes this mask:

```
$ chmod 640 prices.csv
$ getfacl -c prices.csv
user::rw-
user:mia:rw-	#effective:r--
group::r--
mask::r--
other::---
```

Mia's entry is still there, but `#effective` says what's left of it: she can only read. `chmod g+w prices.csv` raises the mask again,
and so does the next `setfacl -m`. The group `ada` didn't get a `w` from that. Its own line still says `r--`. (`getfacl -c` leaves out
the three lines at the top.)

## New files in a folder

An entry on a folder doesn't pass to the files in it. New files take theirs from a second list of the folder, the *default* list. So it
takes two commands:

```sh
setfacl -R -m u:ada:rwX,u:mia:rwX photos       # what is there now
setfacl -R -d -m u:ada:rwX,u:mia:rwX photos    # what comes later
```

The capital `X` means `x` only for folders, and for files that somebody may run already. Name both people. A file that Mia creates belongs
to her, and without `u:ada` Ada couldn't change it, although the folder is hers. `getfacl photos` then shows the second list as well, in
lines such as `default:user:mia:rwx`. In a new file, `rwx` with `#effective:rw-` is normal: it isn't a program.

In a folder with a default list, the [`umask`](/commands/umask/) doesn't count. That repairs the usual trouble of a team folder, where the
group can't change new files. `g::` without a name is the group of the folder:

```sh
sudo setfacl -R -d -m g::rwX /srv/catalogue
```

Others get what the folder allows them: if everybody may write in it, everybody can change the new files. Look with `ls -ld` first. The
permissions of a team folder should end in `---`.

## Remove it

```sh
setfacl -x u:mia prices.csv     # only Mia's entry
setfacl -b prices.csv           # the whole list
setfacl -k photos               # only the default list of a folder
setfacl -R -x u:mia,d:u:mia photos    # Mia's entries in both lists, in the whole folder
```

`d:` stands for the default list. Without it, new files in `photos` still get an entry for Mia. After `-x` of the last name, the `+`
stays, because the mask is still there. `-b` removes that too.

## Copy and save lists

`getfacl prices.csv | setfacl --set-file=- offers.csv` gives `offers.csv` the same list as `prices.csv`.

Before you change many files, save what is there. The file also contains the owners and the ordinary permissions, so it can undo a wrong
`chmod -R` too. Run both lines in the same folder, because the names are relative:

```sh
getfacl -R . > ~/before.acl
sudo setfacl --restore="$HOME/before.acl"
```

Not every copy keeps the lists. `mv`, `cp -p`, `cp -a` and `rsync -aA` do, and `tar` with `--acls`, when it packs and again when it
unpacks. `cp`, `cp -r`, `rsync -a` and `tar` alone lose them.

A copy without the list can give the group more than before, because the mask becomes the permissions of the group. With `rsync -a`,
`-rw-rw----+` turns into `-rw-rw----`, and now the group `ada` really can write. `cp` does the same if the `umask` is `002`. Look at the
copy with `ls -l`.

## Usual mistakes

- **The entry is there, and still "Permission denied".** Either the line has an `#effective`, or an `x` is missing on a folder above.
  Let Mia run `namei -l /srv/shop/letters/1041.txt`. The folder above the line with "Permission denied" keeps her out.
  `setfacl -m u:mia:x letters` opens it for her: she reaches the file, but can't list the others.
- **"setfacl: Option -m: Invalid argument near character 3"**: there's no user with this name. `id mia` checks.
- **"setfacl: prices.csv: Operation not supported"**: there are no lists here, for example on a USB stick with FAT, or in a folder
  that's mounted over NFS. For NFS, set them on the server.
- **A file came into the folder, and Mia can't change it.** `cp` asks for the permissions of the original, and a file with `640` gets the
  mask `r--`: `chmod g+w` on the copy. With `mv`, a file comes without any list: `setfacl -m u:mia:rw` gives it one.
- **Forgotten lists.** `sudo getfacl -R -s -p /srv` prints only the files that have one. Look there when somebody leaves.
