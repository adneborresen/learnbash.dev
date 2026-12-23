---
title: How do I check whether my script runs as root?
description: Compare EUID with 0 to require sudo or to refuse it, find out who called sudo, and start a script again with sudo.
category: Inside a script
keywords: [check if root, run as root, require sudo, EUID, id -u, script needs sudo, permission check, SUDO_USER, not as root]
related: [commands/sudo, commands/id, errors/permission-denied, howto/write-a-file-with-sudo, commands/whoami]
exercises: [borrowed-powers, who-am-i]
setup: |
  allow_sudo
---

```sh
if (( EUID != 0 )); then
  echo "Please run this script with sudo." >&2
  exit 1
fi
```

`EUID` is the number of the user the script runs as. Bash sets it, and root is always number 0. Check at the top, before
the script has changed anything.

```run
cat > setup-shop.sh <<'END'
#!/bin/bash
set -euo pipefail
if (( EUID != 0 )); then
  echo "Please run this script with sudo." >&2
  exit 1
fi
mkdir -p /etc/shop
echo "created /etc/shop"
END
bash setup-shop.sh
sudo bash setup-shop.sh
```

```output
Please run this script with sudo.
created /etc/shop
```

## Refuse to run as root

A script that works on your own files shouldn't run as root: the files it creates would belong to root, and a mistake
could reach the whole system.

```sh
if (( EUID == 0 )); then
  echo "Please run this script without sudo." >&2
  exit 1
fi
```

## Only one line needs it

Then write `sudo` in front of that line, and let the rest run as you. That's safer than the whole script as root:

```sh
sort hosts.new > hosts.sorted
sudo cp hosts.sorted /etc/hosts
```

In cron nobody can type the password, and `sudo` fails. There, put the job into root's own table with
`sudo crontab -e`.

## Start again with sudo

A script can also ask for the rights itself:

```run
cat > restart-shop.sh <<'END'
#!/bin/bash
set -euo pipefail
if (( EUID != 0 )); then
  exec sudo -- "$BASH" "$0" "$@"
fi
echo "$(whoami) restarts: $1"
END
bash restart-shop.sh "web shop"
```

```output
root restarts: web shop
```

`exec` replaces the script with the new one, so nothing after this line runs twice. `"$@"` passes the arguments on.

## Who called sudo?

With `sudo`, `~` and `$HOME` usually mean root's home, not yours. `SUDO_USER` has the name of the person:

```run
cat > who.sh <<'END'
#!/bin/bash
echo "home: $HOME, called by: ${SUDO_USER:-nobody}"
END
sudo bash who.sh
```

```output
home: /root, called by: learner
```

## Usual mistakes

- **`$USER` or `$LOGNAME`** is only a variable from the login. Anybody can change it, and in cron it may be missing.
- **`EUID` in `sh`** is empty. Write `[ "$(id -u)" -eq 0 ]` there; it works in every shell.
- **Root isn't the question.** If the script only needs to write to one folder, test that:
  `[[ -w /srv/shop ]] || exit 1`. Then it also works for a user who has the right without being root.
