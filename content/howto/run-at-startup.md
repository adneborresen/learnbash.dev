---
title: How do I run a script when the machine starts?
description: "Add an @reboot line to your crontab, or write a small systemd service for a program that should keep running."
category: Programs and the machine
keywords: [run at boot, startup script, autostart, "@reboot", start on boot, rc.local, systemd service, run script after restart]
related: [commands/crontab, guides/run-a-script-as-a-service, guides/cron, commands/systemctl, guides/startup-files]
exercises: [every-night-at-three, works-here-not-there]
setup: |
  allow_sudo
  cat > start-shop.sh <<'XSETUPX'
  #!/bin/bash
  echo "starting the shop as $(id -un), in $PWD"
  XSETUPX
  chmod +x start-shop.sh
---

Open your crontab with `crontab -e` and add this line, with the full path of your script:

```sh
@reboot  /home/ada/start-shop.sh >> /home/ada/start-shop.log 2>&1
```

`cron` starts with the machine, and once it's there it runs the `@reboot` lines. They run as you, not as root. The output
goes to a file, because there's no terminal to show it.

Here's how to add the line without an editor. `cron` isn't running on this practice machine, so starting it now is the same as
after a restart:

```run
job="@reboot $HOME/start-shop.sh >> $HOME/start-shop.log 2>&1"
(crontab -l 2> /dev/null; echo "$job") | crontab -
sudo crond; sleep 3
cat start-shop.log
```

```output
starting the shop as learner, in /home/learner
```

On a server, `systemctl status cron` shows whether it runs (Debian and Ubuntu; elsewhere the service is called `crond`).
To test the line there, restart the machine. `sudo systemctl restart cron` isn't enough: cron remembers that the machine has
been running for longer, and skips `@reboot`.

## A program that should keep running

An `@reboot` line starts it once. If it crashes at noon, nobody notices. `systemd` starts it again, and collects its
output. Write `/etc/systemd/system/shop.service`:

```ini
[Unit]
Description=The shop
After=network.target

[Service]
User=ada
ExecStart=/home/ada/start-shop.sh
Restart=on-failure
RestartSec=5

[Install]
WantedBy=multi-user.target
```

Then `sudo systemctl enable --now shop` starts it now and after every restart. The program has to stay in the foreground. If
the script starts it with `&` and ends, systemd stops what's left, and the status is `inactive (dead)`. The guide [Run a script as a
service](/guides/run-a-script-as-a-service/) goes through it step by step.

## When you log in, not when the machine starts

On a server you log in to, `~/.bash_profile` is read once at each login, or `~/.profile` if you don't have that file. On a
desktop, look for "Startup Applications" or "Autostart" in the settings.

## Usual mistakes

- **It works when you start it, but not at startup.** Cron has a short `PATH`, without your own folders, and doesn't read your `~/.bashrc`.
  Test it under similar conditions: `env -i HOME="$HOME" PATH=/usr/bin:/bin sh -c "$HOME/start-shop.sh"`.
- **The network or the database isn't ready yet.** Let the script [wait for it](/howto/wait-until-a-port-answers/). `sleep 60`
  only helps on days when a minute is enough.
- **A line in `~/.bashrc`.** That starts the program in every new terminal, and not at all until somebody opens one.
- **It needs root.** Put the line in root's crontab, with `sudo crontab -e`, instead of `sudo` in the script: nobody is there to
  type a password.
