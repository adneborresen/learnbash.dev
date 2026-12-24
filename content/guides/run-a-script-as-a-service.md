---
title: Run a script as a service with systemd
description: "Let systemd start your script at boot, start it again after a crash and keep its output: the unit file line by line, and how to find errors."
category: Work on servers
keywords: [systemd service, unit file, run script at boot, start script on startup, daemon, restart on failure, ExecStart, bash script as service]
related: [commands/systemctl, commands/journalctl, guides/cron, guides/script-template, guides/processes-and-signals, howto/use-port-80-without-root]
exercises: [keep-it-running, every-night-at-three]
setup: |
  mkdir -p inbox done
  printf 'lamp,2\n' > inbox/order-1.csv
  cat > watch-inbox <<'END'
  #!/usr/bin/env bash
  # Moves finished orders out of the inbox, again and again.
  set -euo pipefail
  cd "${SHOP_DIR:?is not set}"

  running=yes
  trap 'running=no' TERM

  echo "watching $PWD/inbox"
  while [[ $running == yes ]]; do
    for file in inbox/*.csv; do
      [[ -e $file ]] || continue
      mv -- "$file" done/
      echo "moved ${file##*/}"
    done
    sleep 2 &
    wait $! || true
  done
  echo "stopping"
  END
  chmod +x watch-inbox
---

Some scripts never end: they wait for files, answer requests, pass on messages. Started in a terminal, such a
script ends with it. Started with `nohup`, it survives the terminal, but not a crash or a reboot. On most Linux
servers, systemd takes care of that. It starts the script at boot, starts it again when it fails, and keeps what
it prints.

This practice machine has no systemd, so the steps with `systemctl` are to read here and to use on your server.
The script itself runs here.

## 1. A script that behaves well

This one moves finished orders out of an inbox. Try it first without systemd:

```run
cat watch-inbox
SHOP_DIR=~ timeout 5 ./watch-inbox
```

```output
...
watching /home/learner/inbox
moved order-1.csv
stopping
```

`timeout` sent it the signal `TERM` after five seconds, as systemd does when it stops a service. What makes the
script a good service:

- **It stays in the foreground.** No `&` at the end, no `nohup`. systemd wants to watch the process it started.
- **It writes to the normal output.** systemd collects it. The script needs no log file of its own.
- **It gets its settings from variables**, here `SHOP_DIR`, and says so when one is missing.
- **It ends when it gets `TERM`, at a good point.** Without the `trap`, Bash would end at once, perhaps between two
  steps that belong together. With it, the script first moves the files it has begun with. A trap has to wait until
  the current command has ended, but it can interrupt `wait`. That's why it says `sleep 2 &` and `wait`.

## 2. The unit file

Put the script in a place that doesn't depend on somebody's home folder. Give it a user of its own, who may only
write where the script has to:

```sh
sudo cp watch-inbox /usr/local/bin/
sudo useradd --system shop
sudo mkdir -p /srv/shop/inbox /srv/shop/done
sudo chown shop /srv/shop/inbox /srv/shop/done
```

Then create `/etc/systemd/system/watch-inbox.service`:

```ini
[Unit]
Description=Moves finished orders out of the inbox

[Service]
User=shop
Environment=SHOP_DIR=/srv/shop
ExecStart=/usr/local/bin/watch-inbox
KillMode=mixed
Restart=on-failure
RestartSec=5

[Install]
WantedBy=multi-user.target
```

| Line | Meaning |
|---|---|
| `Description` | What `systemctl status` shows |
| `User` | Who runs it. Without this line it's root, which a script like this doesn't need |
| `Environment` | A variable for the script. Several: one line each |
| `ExecStart` | What to start, with its full path |
| `KillMode=mixed` | To stop it, send `TERM` to the script only. Otherwise a running `mv` gets it too, and stops in the middle |
| `Restart=on-failure` | Start it again if it ends with an error, not if somebody stops it |
| `RestartSec` | Wait this many seconds before that |
| `WantedBy` | Start it at every normal boot, once it's enabled |

Passwords don't belong in this file: everybody on the machine can read it. Put them into a file that only root can
read (mode 600), one `NAME=value` on each line, and add `EnvironmentFile=/etc/watch-inbox.env`. systemd reads it
before it starts the script as `shop`.

## 3. Start it

```sh
sudo systemctl daemon-reload                 # read the new file
sudo systemctl enable --now watch-inbox      # start now and at every boot
systemctl status watch-inbox
```

`sudo systemctl disable --now watch-inbox` stops it and keeps it from starting at the next boot.

After a change to the unit file: `daemon-reload` again, then `sudo systemctl restart watch-inbox`. After a change
to the script only, `restart` is enough.

## 4. Read what it says

```sh
sudo journalctl -u watch-inbox -n 50     # the last 50 lines
sudo journalctl -u watch-inbox -f        # follow
```

Every line that the script prints is there, with its time, errors included. Without `sudo`, most users see nothing.
After a stop, `Killing process … (sleep) with signal SIGKILL` is normal here: the script has ended, and systemd removes the
`sleep` that it was waiting for.

## It doesn't start

`systemctl status` shows a code for the usual causes:

| It says | Cause |
|---|---|
| `status=203/EXEC` | The file can't be started: wrong path, no `x` permission, no or a wrong first line `#!`. Or it's in a folder that the user in `User=` may not enter, such as your home folder |
| `status=217/USER` | The user in `User=` doesn't exist |
| `status=200/CHDIR` | The folder in `WorkingDirectory=` doesn't exist |
| `status=127` | The script ran, but a command in it wasn't found |
| `Start request repeated too quickly` | It was started 5 times within 10 seconds and systemd gave up. The reason is further up in the journal |
| `activating (auto-restart)` | It has failed, and systemd waits for `RestartSec` before it tries again |

"It works in my terminal, but not as a service" has the same reasons as with cron. Your `.bashrc` isn't read, so
`PATH` has only the folders of the system, without `~/bin`, and your variables are missing. The current folder is `/`.
You can try the script under similar conditions. `env -i` starts a command with an empty environment:

```run
cd /
env -i PATH=/usr/bin:/bin ~/watch-inbox
cd
```

```output
/home/learner/watch-inbox: line 4: SHOP_DIR: is not set
```

If it only fails at boot, perhaps the network isn't ready yet. Add two lines under `[Unit]`:
`Wants=network-online.target` and `After=network-online.target`.

## Service or timer?

- It has to run **all the time**: a service, as here.
- It has to run **at certain times** and then end: [a timer](/guides/systemd-timers/) or [cron](/guides/cron/).
  The service of a timer has `Type=oneshot` and no `Restart`.

A loop with `sleep 86400` in a service is a timer built by hand. It runs at a different time after every restart.

## Usual mistakes

- **`&` or a pipe in `ExecStart`.** systemd isn't a shell: the script gets `&` or `|` as an argument. Leave out the
  `&`, and put the pipe into the script.
- **A script with a mistake in it.** systemd starts it again and again. With `RestartSec=5` that never ends, because
  5 starts take longer than 10 seconds, and `systemctl --failed` doesn't show it. Watch the journal after the first
  start. If systemd should give up after a while, add `StartLimitIntervalSec=60` and `StartLimitBurst=5` under `[Unit]`: five starts in a minute, no more.
- **Forgotten `enable`.** The service runs, until the next reboot. If `enable` answers `The unit files have no installation
  config`, the section `[Install]` is missing.
- **A changed unit file without `daemon-reload`.** systemd goes on with the old version, and warns about it in
  `status`.
