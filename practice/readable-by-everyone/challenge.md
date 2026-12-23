---
id: readable-by-everyone
title: Readable by everyone
kind: drill
level: Medium
topics: [permissions, search]
check: state
---

## Task

`~/servers` has a folder for every server, with its keys in it. A private key is a file whose name
ends in `.key`. Some of them can be read by every user of this machine, and that must stop.

Lock every private key that others can read: afterwards only you may read and write it, and nobody
else can do anything with it (`-rw-------`).

- Private keys that others *can't* read keep their permissions. The backup program, for example,
  reads one of them through its group.
- Everything else keeps its permissions too: public keys (`.pub`), lists, and folders.

## Hint 1

`ls -lR` shows what is there. The seventh of the nine letters is what counts here. One command can
look for exactly that in all folders, and change what it finds.

## Hint 2

`find` has the test `-perm`. With a dash in front, as in `-perm -o=r`, it asks whether at least this
permission is set, whatever the others are. Combine it with the type and the name, look at the list,
then change the permissions with `-exec`.

## Explanation

```sh
find ~/servers -type f -name '*.key' -perm -o=r -exec chmod 600 {} +
```

`-perm -o=r` is true when others have the permission to read. The dash means "at least these". In
numbers it is `-perm -4`: 4 is reading, and it stands in the last place, the one for others.

Without the dash, `-perm 644` fits only files with exactly `rw-r--r--`. It misses `604`, `444` and
`666`, and others can read those just as well. When you look for a weakness, ask for the one
permission that matters, not for the usual combination.

`chmod 600` sets all nine at once: reading and writing for the owner, nothing for the group and
others. `chmod o-r` would only take away the reading. Others could still write to a key with `666`,
and the group could still read it.

`-type f` matters because of the folder `web02.key`. Others may read it like most folders, and with
`600` it couldn't be entered any more, not even by you: a folder needs `x` for that.

Doing it to all keys, `find … -name '*.key' -exec chmod 600 {} +`, is quicker to type, but it takes
the key away from the backup program. Look before you change anything:

```sh
find ~/servers -type f -name '*.key' -perm -o=r -ls
```

A private key that others could read should be replaced, not only locked. You don't know who has
copied it.
