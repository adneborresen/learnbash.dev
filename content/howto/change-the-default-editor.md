---
title: How do I change the default editor?
description: "Choose which editor crontab -e, git commit, sudoedit and visudo open: for one time, for yourself with EDITOR in ~/.bashrc, or for the whole machine."
category: Programs and the machine
keywords: [change default editor linux, set editor to nano, crontab -e opens vim, git commit opens vim, change editor to vim, select-editor, update-alternatives editor, core.editor, visudo nano, export EDITOR, VISUAL, sudo -E]
related: [commands/nano, howto/leave-vim, commands/crontab, commands/visudo, guides/startup-files, syntax/environment-variables]
exercises: []
---

```sh
echo 'export EDITOR=nano' >> ~/.bashrc
source ~/.bashrc
```

From now on, `crontab -e`, `git commit`, `sudoedit` and `less` (with the key `v`) open `nano`. For Vim, write `vim` instead. In Zsh, the
file is `~/.zshrc`.

For one time only, put it in front of the command:

```sh
EDITOR=nano crontab -e
```

(On this practice machine, `EDITOR` is `nano` already. We tried the commands on Ubuntu 24.04 and 26.04.)

## Which editor is it now?

Each program looks at several places, and takes the first one that says something:

| Program | Where it looks, in this order |
|---|---|
| `crontab -e` | `VISUAL`, `EDITOR`, on Debian and Ubuntu your choice in `select-editor`, the default of the system |
| `git` | `GIT_EDITOR`, `core.editor` in its settings, `VISUAL`, `EDITOR`, the default of the system |
| `sudoedit`, `visudo` | `SUDO_EDITOR`, `VISUAL`, `EDITOR`, the default of the system |
| `less`, key `v` | `VISUAL`, `EDITOR`, the default of the system |

So `VISUAL` wins over `EDITOR`. If your change does nothing, look whether it's set:

```sh
echo "VISUAL=$VISUAL EDITOR=$EDITOR"
git var GIT_EDITOR
```

The second line shows what `git` would open. The default of the system is often `vi`, and `nano` on Ubuntu.

## Only for git

```sh
git config --global core.editor nano
```

This goes before `EDITOR`. An editor with a window has to wait until you close the file. Otherwise `git` goes on at once, and says
`Aborting commit due to empty commit message.` For Visual Studio Code, that's `code --wait`:

```sh
git config --global core.editor 'code --wait'
```

## Debian and Ubuntu: crontab asks

The first `crontab -e` shows a list, if there's more than one editor and `EDITOR` isn't set:

```
no crontab for ada - using an empty one
Select an editor.  To change later, run select-editor again.
  1. /bin/nano        <---- easiest
  2. /usr/bin/vim.tiny

Choose 1-2 [1]:
```

If you took the wrong one, run `select-editor` and choose again. The answer is kept in `~/.selected_editor`, only for you.

## For everybody on the machine

On Debian and Ubuntu, the command `editor` stands for the default of the system. It's a link, and you choose where it leads:

```sh
sudo update-alternatives --config editor
```

```
There are 2 choices for the alternative editor (providing /usr/bin/editor).

  Selection    Path               Priority   Status
------------------------------------------------------------
* 0            /bin/nano           40        auto mode
  1            /bin/nano           40        manual mode
  2            /usr/bin/vim.tiny   15        manual mode

Press <enter> to keep the current choice[*], or type selection number:
```

Type a number and press Enter. An editor that isn't in the list has to be installed first. `sudo update-alternatives --auto editor` goes
back to what the system would choose. This changes nothing for people who have set `EDITOR`, and nothing for the `crontab -e` of those who
have used `select-editor`.

`update-alternatives --get-selections` lists what else can be chosen this way, for example `pager`, `awk`, and `x-www-browser` on a
desktop. **`python3` isn't one of them, and shouldn't be made one:** parts of Ubuntu itself are written for the version behind that name,
and stop working with another. If you need a different version, call it by its full name, such as `python3.12`, or use a virtual environment.

## With sudo

`sudo` throws your variables away. That's why `sudo visudo` opens the default of the system, whatever you've set. And `sudo crontab -e`,
which opens root's table and not yours, asks again with its list. Name the editor **behind** `sudo`:

```sh
sudo EDITOR=nano crontab -e
sudo EDITOR=nano visudo
```

You may know `sudo -E`, which passes on all variables. Ubuntu 26.04 ignores it:

```
sudo: preserving the entire environment is not supported, '-E' is ignored
```

To let `sudo` always keep these two variables, open a rule file with `sudo visudo -f /etc/sudoers.d/editor`, and write this line. It's for
the members of the group `sudo` (on Fedora and Red Hat, that's `wheel`):

```
Defaults:%sudo env_keep += "EDITOR VISUAL"
```

In all these cases, the editor runs as root, with everything it can do. To change a file of the system, `sudoedit /etc/hosts` is the better
way: it opens a copy with your own editor and your own rights, and puts it in place when you're done.

## Usual mistakes

- **`EDITOR=nano` without `export`.** Then only the shell knows it, and not the programs it starts.
- **`crontab: "nosuch" exited with status 127`**, or `error: unable to start editor 'nosuch'` from `git`: the name is mistyped, or the
  editor isn't installed. `sudoedit` and `visudo` say nothing and take the default.
- **`EDITOR=nano sudo visudo`**: the variable is on the wrong side of `sudo`, which drops it.
- **`alternative /usr/bin/nano for editor not registered; not setting`**, after `update-alternatives --set`: the path has to be the one from
  the list, here `/bin/nano`.
- **An alias**, such as `alias vi=nano`. It's only for what you type yourself. Other programs don't know it.
- **You're in Vim right now** and want to get out: [How do I leave Vim?](/howto/leave-vim/)
