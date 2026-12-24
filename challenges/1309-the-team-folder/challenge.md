---
id: the-team-folder
title: The team folder
module: users-permissions
concept: "New files that belong to the folder's group"
introduces: [setgid]
reuses: [sudo, chown, chmod, folder permissions, umask, "ls -l"]
check: state
---

## Story

The drivers Mina, Oscar and Tevita keep notes about their routes in `/srv/routes`: roadworks, gates,
dogs. All three are in the group `drivers`, and so is the folder. But every note that Mina writes
belongs to the group `mina`, and then Oscar can't read it. Every evening Pilar in the office gives the
day's notes to the right group by hand. During the day, the drivers phone each other.

## Goal

- Whatever anybody creates in `/srv/routes` **from now on** belongs to the group `drivers` by itself,
  also in new folders inside it.
- The notes that are there today belong to the group `drivers` as well.
- The drivers can still use the folder as before, and everybody else is still kept out.

Look at `sudo ls -l /srv/routes` first. You can test a new note with
`echo test | sudo tee /srv/routes/test.txt`: which group does it get?

## Hint 1

A new file normally gets the main group of the person who creates it, and that is Mina's own group.
`chown` helps with the notes of today, but not with those of tomorrow. What has to change is the folder,
so that it passes its own group on to new files.

## Hint 2

There is a permission besides `r`, `w` and `x` for this, called **setgid**, with the letter `s`. For a
folder's group you add it like any other permission, with `chmod g+`. It only counts for new files, so
the ones that are there still need `chown -R` with the group.

## Hint 3

```sh
sudo chmod g+s /srv/routes
sudo chown -R :drivers /srv/routes
```

Then create a test note again and look at its group with `sudo ls -l /srv/routes`.

## Explanation

With `g+s`, the group's `x` turns into an `s` in the listing:

```
drwxrws--- 2 root drivers 100 Dec 23 09:00 /srv/routes
```

This is the **setgid** bit ("set group ID"). It changes one thing: a new file in this folder gets the
**folder's** group instead of the main group of whoever creates it. A new folder inside gets the group
and the `s` too, so it goes on like that all the way down.

| Mina creates a note | Owner | Group |
|---|---|---|
| in an ordinary folder | `mina` | `mina` |
| in a folder with `g+s` | `mina` | `drivers` |

As a number, setgid is a 2 in front of the other three digits. `chmod 2770 /srv/routes` sets everything
about such a folder at once. To take the `s` away again, use `chmod g-s`: a plain `chmod 770` leaves it
on a folder.

What it doesn't do:

- **Files that are already there** keep their group. That's why you needed `chown` as well, one last
  time. Folders that are already there don't get the `s` either:
  `sudo find /srv/routes -type d -exec chmod g+s {} +` catches them all.
- **It doesn't change the permissions of new files.** These still come from the `umask` of the person
  who writes. With 022 or 027, the group may only read a new file. If the drivers want to change each
  other's notes, all of them need a `umask` like 007, which leaves the group its `w`.
- **`mv` brings the old group along.** It moves the file that exists. `cp` creates a new one, which gets
  the folder's group.

The usual wrong turn is `chmod 777`. Then the folder is open to every user and program of the machine,
and Mina's notes still belong to the group `mina`.

A group, a folder that belongs to it, `2770`, and a suitable `umask`: that's how teams share files on
nearly every Linux server.
