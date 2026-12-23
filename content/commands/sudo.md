---
title: sudo
description: Runs one command with the rights of root, the administrator, or of another user.
category: Permissions and users
keywords: [run as root, run as administrator, superuser, admin rights, sudo su, become root, root shell]
usage: sudo [OPTION]... COMMAND [ARGUMENT]...
options:
  - flags: ["-u", "--user"]
    arg: USER
    text: Run the command as this user instead of root.
  - flags: ["-g", "--group"]
    arg: GROUP
    text: Run the command with this group as its main group.
  - flags: ["-i", "--login"]
    text: Start a login shell as root (or as the user given with -u), in that user's home folder.
  - flags: ["-s", "--shell"]
    text: Start a shell as root in the current folder, without a complete login.
  - flags: ["-l", "--list"]
    text: Show what you are allowed to do with sudo on this machine.
  - flags: ["-e", "--edit"]
    text: Edit a file that belongs to root in your own editor, working on a copy.
  - flags: ["-E", "--preserve-env"]
    text: Keep your environment variables for the command, where the settings allow it.
  - flags: ["-H", "--set-home"]
    text: Set HOME to the other user's home folder.
  - flags: ["-S", "--stdin"]
    text: Read the password from the input instead of the terminal.
  - flags: ["-n", "--non-interactive"]
    text: Never ask for a password; fail instead. For scripts.
  - flags: ["-k", "--reset-timestamp"]
    text: Forget that you typed your password, so that the next sudo asks again.
  - flags: ["-v", "--validate"]
    text: Ask for the password now, or extend the time until the next question, without running anything.
related: [commands/su, commands/id, commands/chown, guides/permissions, errors/not-in-the-sudoers-file]
exercises: [borrowed-powers, as-someone-else]
setup: |
  allow_sudo
  useradd -m -s /bin/bash ada
  echo 'closed on Monday' > /etc/shop-notice
  chmod 600 /etc/shop-notice
  echo 'draft' > plan.txt
  chmod 600 plan.txt
---

## Run one command as root

Put `sudo` in front of the command that was refused:

```run
cat /etc/shop-notice
sudo cat /etc/shop-notice
```

```output
cat: /etc/shop-notice: Permission denied
closed on Monday
```

On most systems `sudo` asks for a password: **your own**, not root's. Nothing appears while you type it,
or, in [Ubuntu 26.04](/guides/ubuntu-26-04/), a star for every character.
For some minutes afterwards it doesn't ask again. This practice machine never asks.

Forgot the `sudo`? `sudo !!` repeats the last command with it.

## Use it for the one command that needs it

Root may do everything, including deleting the system. `sudo` isn't a cure for every "Permission
denied": first look at whose file it is (`ls -l`). Files you create with `sudo` belong to root, and
then you need `sudo` for them the next time as well.

`sudo -l` lists what you may do. On many servers that's only a few commands.

## sudo and > don't work together

```run
sudo echo "closed on Tuesday" > /etc/shop-notice
```

```output
-bash: /etc/shop-notice: Permission denied
```

Your own shell opens the file for `>`, before `sudo` starts. Let a program that runs as root do the
writing. `tee` writes its input to a file (`tee -a` adds to the end):

```run
echo "closed on Tuesday" | sudo tee /etc/shop-notice
```

```output
closed on Tuesday
```

To change a file like this by hand, use `sudoedit /etc/shop-notice` (the same as `sudo -e`). It opens
a copy in your own editor and puts it back when you're done.

## As another user

`-u` runs the command as somebody else. That's how you find out what a service or a colleague can
really reach:

```run
sudo -u ada whoami
sudo -u ada cat ~/plan.txt
```

```output
ada
cat: /home/learner/plan.txt: Permission denied
```

## Several commands

For a whole session as root, `sudo -i` opens a login shell. The prompt then ends in `#`, and
`exit` brings you back. For a few commands that belong together, give them to a shell:

```run
sudo bash -c 'cd /root && pwd'
```

```output
/root
```

`cd` alone can't work with `sudo`, because it's part of the shell and not a program.

## In scripts

Don't put `sudo` in front of every line. Check once at the start that the script runs as root, and
let people start it with `sudo ./script.sh`:

```sh
if [ "$(id -u)" -ne 0 ]; then
  echo "Please run this with sudo." >&2
  exit 1
fi
```

## Usual mistakes

- **"NAME is not in the sudoers file"**: you aren't allowed to use `sudo` here. An administrator can
  add you to the right group, `sudo` on Debian and Ubuntu, `wheel` on Fedora and Red Hat.
- **"command not found", but only with `sudo`.** Aliases such as `ll` belong to your shell: write
  `sudo ls -l`. And `sudo` searches its own short list of folders instead of your `PATH`: give the full
  path, `sudo ~/bin/backup`.
- **A variable is empty.** `sudo` starts with a clean environment. Pass what's needed:
  `sudo BACKUP_DIR=/srv/backup ./backup.sh`.
- **Editing `/etc/sudoers` with an ordinary editor.** One typing error and `sudo` stops working for
  everybody. `sudo visudo` checks the file before saving it.
- **`curl … | sudo bash`** hands your machine to whoever wrote that page. Download the script, read
  it, then run it.
