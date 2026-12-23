---
title: visudo
description: Edits the rules for sudo safely. It checks them before saving, so that a typing mistake can't lock everybody out.
category: Permissions and users
keywords: [edit sudoers, /etc/sudoers.d, allow one command with sudo, NOPASSWD, sudo without password, "syntax error sudoers", give sudo rights]
usage: visudo [OPTION]... [FILE]
options:
  - flags: ["-c", "--check"]
    text: Only check the rules for mistakes, without editing.
  - flags: ["-f", "--file"]
    arg: FILE
    text: Edit or check this file instead of /etc/sudoers.
  - flags: ["-s", "--strict"]
    text: Also report names that are used but not defined.
  - flags: ["-q", "--quiet"]
    text: Print no details, for scripts that only need the exit status of a check.
related: [commands/sudo, errors/not-in-the-sudoers-file, commands/groups, commands/usermod, guides/permissions]
exercises: [borrowed-powers]
setup: |
  allow_sudo
  groupadd webteam
  useradd -m -s /bin/bash -G webteam ben
  printf '#!/bin/bash\necho "shop restarted"\n' > /usr/local/bin/restart-shop
  chmod 755 /usr/local/bin/restart-shop
---

## Why not with an ordinary editor?

The file `/etc/sudoers` says who may use `sudo`, and for what. A mistake in it can take that right away from everybody, also from
you, and then nobody can repair it. `visudo` works on a copy and only saves it when the rules can be read.

## Do you need a rule at all?

To give somebody all rights, add them to the group that has them: `sudo usermod -aG sudo ada` on Debian and Ubuntu, `wheel`
instead of `sudo` on Fedora and Red Hat. You need a rule of your own if somebody should be allowed to do **one thing** and nothing
else.

## Add a rule in its own file

Leave `/etc/sudoers` as it is, and put your rules into a file in `/etc/sudoers.d`. It survives updates, and you can remove it
later without searching:

```sh
sudo visudo -f /etc/sudoers.d/webteam
```

An editor opens. This line lets everybody in the group `webteam` restart the shop:

```
%webteam ALL=(root) /usr/local/bin/restart-shop
```

| Part | Meaning |
|---|---|
| `%webteam` | who: `%` stands for a group, a name without it is a user |
| `ALL` | on which machines; nearly always `ALL` |
| `(root)` | as which user |
| `/usr/local/bin/restart-shop` | which command, always with its full path |

If the editor is `vi` and you'd rather have another one: `sudo EDITOR=nano visudo -f /etc/sudoers.d/webteam`.

## When you've made a mistake

After saving, `visudo` shows the line and asks. `e` opens the editor again, `x` leaves and changes nothing:

```
/etc/sudoers.d/webteam:1:47: syntax error
%webteam ALL=(root /usr/local/bin/restart-shop
                                              ^
What now?
```

`Q` would save the mistake. Newer versions of `sudo` skip a line they can't read; before 1.9.3, `sudo` then refused to work at all.

## Check, then install

In a script there's no editor. Write the rule into a normal file, check it, and only then copy it:

```run
echo '%webteam ALL=(root) /usr/local/bin/restart-shop' > webteam
visudo -cf webteam
sudo install -m 440 webteam /etc/sudoers.d/webteam
```

```output
webteam: parsed OK
```

`visudo -c` alone checks everything, also the files in the folder:

```run
sudo visudo -c
```

```output
/etc/sudoers: parsed OK
...
/etc/sudoers.d/webteam: parsed OK
```

A file that isn't in this list isn't used. `sudo` ignores names with a dot, such as `webteam.conf`, without saying so.

## Try it as that user

Ben is in the group. He may run this command, and no other:

```run
sudo -u ben sudo restart-shop
sudo -u ben sudo whoami
```

```output
shop restarted
Sorry, user ben is not allowed to execute '/usr/bin/whoami' as root on learnbash.
```

`sudo -l -U ben` lists what Ben may do. Keep a second terminal with a root shell open until you've tried it, as a way back.

## Without a password, for one command

A script or a cron job can't type a password. `NOPASSWD:` allows that, and should only stand in front of a single command:

```
deploy ALL=(root) NOPASSWD: /usr/bin/systemctl restart shop
```

`ALL=(ALL) NOPASSWD: ALL` turns the smallest hole in that account into full control of the machine.

## Usual mistakes

- **Allowing a command that can do more.** `vi`, `less`, `find` or `tar` with `sudo` can start a shell, and then the user is root.
  The same goes for a script that the user may change: it must belong to root.
- **`expected a fully-qualified path name`**: write `/usr/bin/systemctl`, not `systemctl`. `type -p systemctl` shows the path.
- **More arguments than intended.** A command without arguments in the rule may be called with any. With `""` behind it, only
  without.
- **The rule has no effect.** If several fit, the last one counts. Files are read in alphabetical order, and rules in
  `/etc/sudoers` that stand after the line `@includedir` come later still.
- **Nobody can use `sudo` any more.** Start the machine in recovery mode, or use the console of your provider, and run `visudo`
  there as root.
