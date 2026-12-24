---
title: How do I set an environment variable for good?
description: "Keep an environment variable after closing the terminal: export it in ~/.bashrc. Where it belongs for all users, cron and services."
category: Programs and the machine
keywords: [permanent environment variable, set variable permanently, export permanently, bashrc, persist PATH, /etc/environment, environment variable gone after restart]
related: [syntax/environment-variables, guides/startup-files, commands/export, howto/add-a-line-once, howto/read-a-settings-file]
exercises: [pass-it-on, find-your-own-commands, a-shorter-name]
setup: |
  allow_sudo
---

```run
echo 'export SHOP_DATA=/srv/shop' >> ~/.bashrc
. ~/.bashrc
echo "$SHOP_DATA"
```

```output
/srv/shop
```

An `export` at the prompt is gone when you close the terminal. Bash reads `~/.bashrc` whenever you open one, so a line there
sets the variable again. The second command reads the file now, for the terminal that's already open. In zsh, as on a Mac,
the file is `~/.zshrc`.

## Where it belongs

| The variable is for | Write | Into |
|---|---|---|
| your terminals | `export NAME=value` | `~/.bashrc` |
| everybody who logs in | `export NAME=value` | a file in `/etc/profile.d/`, with a name that ends in `.sh` |
| programs you start from the desktop too | `NAME=value` | `/etc/environment` |
| a cron job | `NAME=value` | the top of the crontab |
| a systemd service | `Environment=NAME=value` | the service's file, below `[Service]` |
| one project only | `export NAME=value` | a file there, read with `. ./settings.sh` |

`/etc/environment` isn't a script: no `export`, and `$HOME` isn't replaced. Debian, Ubuntu and Fedora read it when somebody
logs in.

## For all users

```run
echo 'export SHOP_REGION=north' | sudo tee /etc/profile.d/shop.sh
bash -l -c 'echo "$SHOP_REGION"'
```

```output
export SHOP_REGION=north
north
```

`-l` starts Bash as after a login. The others see the variable when they log in the next time.

## Add a folder to `PATH`

Use single quotes, so that `$HOME` and `$PATH` get into the file as they are:

```run
echo 'export PATH="$HOME/bin:$PATH"' >> ~/.bashrc
tail -n 1 ~/.bashrc
```

```output
export PATH="$HOME/bin:$PATH"
```

## Change it or get rid of it

Edit the line in the file: `nano ~/.bashrc`. The terminals that are open keep the old value until you type
`unset SHOP_DATA` or close them.

## Usual mistakes

- **`>` instead of `>>`** replaces the whole `~/.bashrc` by one line. Make a copy first: `cp ~/.bashrc ~/.bashrc.bak`.
- **It isn't there over SSH.** Then `~/.bash_profile` doesn't read `~/.bashrc`. See
  [startup files](/guides/startup-files/).
- **A program that's running doesn't notice.** It got its variables when it started. Restart it.
- **It's missing with `sudo`, in cron or in a service.** None of them reads your `~/.bashrc`. Use the table.
- **A password in `~/.bashrc`** is passed on to every program you start.
  [Keep it in a file of its own](/howto/keep-passwords-out-of-scripts/).
