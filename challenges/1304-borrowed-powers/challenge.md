---
id: borrowed-powers
title: Borrowed powers
module: users-permissions
concept: "Running one command as root with sudo"
introduces: [sudo]
reuses: [permissions, "ls -l", cat, echo, "|", tee, ">>"]
check: state
---

## Story

On working days, the alarm in the warehouse switches itself off at seven in the morning. On days when
the shop is closed, it has to stay on. It knows those days from a list, `/etc/alarm/closed-days`. This
year the shop also stays closed on 2 January 2027, and that date isn't in the list yet.

The list belongs to `root`, the administrator, and nobody else can even read it. That's how it should
be. But from today you may use `sudo` on this machine: it runs a single command as root.

## Goal

Add the line

```
2027-01-02
```

to the end of `/etc/alarm/closed-days`.

- The other lines stay as they are.
- The file still belongs to `root` and has the permissions it has now, so that nobody else can read or
  change it.

Read the file before you add anything, and read it again afterwards.

## Hint 1

`cat /etc/alarm/closed-days` says "Permission denied". Write `sudo` in front of the same command, and
root runs it for you. Reading works now.

Then you may try `sudo echo "2027-01-02" >> /etc/alarm/closed-days`, and it is refused. Who opens the
file here: `echo`, or somebody else?

## Hint 2

The `>>` belongs to your own shell. It opens the file before `sudo` even starts, and your shell isn't
root. So the writing has to be done by a command that runs as root. You know one that writes its input
to a file and can add to the end: `tee -a`.

## Hint 3

```sh
echo "2027-01-02" | sudo tee -a /etc/alarm/closed-days
```

`echo` needs no special powers. Only `tee`, which opens the file, runs as root. Don't forget the `-a`:
without it, `tee` replaces the whole list.

## Explanation

**root** is the administrator of a Linux machine: the user with the number 0, who isn't stopped by any
permissions. You don't work as root all day, because then nothing stops a typing mistake either.
**`sudo`** runs one command as root, and afterwards you are yourself again:

```sh
cat /etc/alarm/closed-days         # Permission denied
sudo cat /etc/alarm/closed-days    # works
```

On most systems, `sudo` asks for a password first: **your own**, not root's. Often you see
nothing while you type it, not even stars, but it arrives. This practice machine doesn't ask.

And why is this refused, although it begins with `sudo`?

```sh
sudo echo "2027-01-02" >> /etc/alarm/closed-days
```

Your shell reads the whole line first and prepares it. It sees `>>` and opens the file, as you, and gets
`Permission denied`. `sudo` and `echo` never even start. And if they did, root's powers would go to
`echo`, which only prints a date. Anybody can do that. The powers must go to the command that opens the
file:

| Way | What runs as root |
|---|---|
| `echo … \| sudo tee -a FILE` | `tee`, which adds its input to the file |
| `sudo nano FILE` | the editor |
| `sudo bash -c 'echo … >> FILE'` | a whole shell, which opens the file for its own `>>` |

The usual mistakes:

- **Loosening the permissions instead.** `sudo chmod 666 FILE` makes `>>` work, for you and for every
  other user and program of the machine, and usually for ever, because nobody remembers to change it
  back.
- **`sudo` out of habit.** A file that you create with `sudo` in your home folder belongs to root, and
  next time you can't change it without `sudo`. After "Permission denied", look at `ls -l` first: whose
  file is it, and are you meant to change it?
- **`sudo cd /root`** can't work, because `cd` is a part of the shell and not a program. Use
  `sudo ls /root`.

Who may use `sudo`, and for what, is written down in `/etc/sudoers` and in the files in
`/etc/sudoers.d`. `sudo -l` shows what you may do.
