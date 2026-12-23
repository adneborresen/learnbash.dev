---
title: systemctl
description: Starts, stops and checks services such as web servers and databases, on systems with systemd.
category: Disk and system
keywords: [start service, restart service, service status, enable at boot, stop service, systemd, unit file, failed service, systemd tutorial, is a service running, list running services, list services, show running services]
usage: systemctl [OPTION]... COMMAND [UNIT]...
options:
  - flags: ["--now"]
    text: With enable or disable, also start or stop the service at once.
  - flags: ["-l", "--full"]
    text: Show long lines completely instead of cutting them off.
  - flags: ["--no-pager"]
    text: Print everything at once instead of page by page, for scripts.
  - flags: ["-t", "--type"]
    arg: TYPE
    text: Show only units of this type, such as service or timer.
  - flags: ["--state"]
    arg: STATE
    text: Show only units in this state, such as failed or running.
  - flags: ["--failed"]
    text: Show only units that have failed.
  - flags: ["-a", "--all"]
    text: Also show units that aren't active.
  - flags: ["-q", "--quiet"]
    text: Print nothing; the exit status answers the question.
  - flags: ["-n", "--lines"]
    arg: NUMBER
    text: With status, show this many of the newest log lines.
  - flags: ["--user"]
    text: Work with your own services instead of the system's.
related: [commands/journalctl, commands/ps, commands/ss, guides/website-is-down, guides/first-hour-on-a-server, guides/run-a-script-as-a-service]
exercises: []
---

Debian, Ubuntu, Fedora, Red Hat and most other servers use systemd to run their services, and
`systemctl` is how you talk to it. This practice machine has no systemd. The output comes from an Ubuntu
server.

## Is it running?

```sh
sudo systemctl status nginx
```

```
● nginx.service - A high performance web server and a reverse proxy server
     Loaded: loaded (/usr/lib/systemd/system/nginx.service; enabled; preset: enabled)
     Active: active (running) since Wed 2026-12-23 11:40:34 UTC; 55s ago
       Docs: man:nginx(8)
   Main PID: 1965 (nginx)
      Tasks: 3 (limit: 1709)
     Memory: 2.4M (peak: 5.4M)
        CPU: 984ms
     CGroup: /system.slice/nginx.service
             ├─1965 "nginx: master process /usr/sbin/nginx …"
             ├─1967 "nginx: worker process"
             └─1968 "nginx: worker process"

Dec 23 11:40:33 web01 systemd[1]: Starting nginx.service - A high performance web server…
Dec 23 11:40:34 web01 systemd[1]: Started nginx.service - A high performance web server…
```

Two lines matter most:

- **Active** says what it's doing now: `active (running)`, `inactive (dead)` for stopped, or `failed`.
  `activating (auto-restart)` means that it has failed too, and is about to be started again.
- **Loaded** says in the middle whether it starts with the system: `enabled` or `disabled`.

The last lines are its newest messages. Without `sudo` they can be missing. If it opens page by page, `q`
closes it.

## Start, stop, restart

```sh
sudo systemctl start nginx
sudo systemctl stop nginx
sudo systemctl restart nginx
sudo systemctl reload nginx
```

`restart` stops the service and starts it again, which breaks off connections. `reload` only reads the
settings again; not every service can do it. None of them prints anything when it works. Many services
print nothing either when they fail right after the start, so look at `status` afterwards.

Check the settings before you restart. A mistake in them means the service stops and doesn't come
back. Many programs have a test: `sudo nginx -t`, `sudo apachectl configtest`, `sudo sshd -t`.

## Start it with the system

Starting now and starting at every boot are two different things:

```sh
sudo systemctl enable nginx          # at every boot, from the next one on
sudo systemctl enable --now nginx    # and also right now
sudo systemctl disable --now nginx   # neither
```

## Which services are there?

```sh
systemctl list-units --type=service --state=running    # what runs now
systemctl list-unit-files --type=service --state=enabled    # what starts with the system
```

## What has failed?

```sh
systemctl --failed
```

```
  UNIT          LOAD   ACTIVE SUB    DESCRIPTION
● nginx.service loaded failed failed A high performance web server and a reverse proxy server
…
1 loaded units listed.
```

Then read why: `sudo journalctl -u nginx -n 50`. A service that systemd starts again and again isn't in this
list: between two attempts, its state is `activating`.

## Your own service

A service is described by a small file, for example `/etc/systemd/system/shop.service`:

```ini
[Unit]
Description=Shop web application
After=network.target

[Service]
User=shopapp
WorkingDirectory=/srv/shop
ExecStart=/srv/shop/bin/server --port 8080
Restart=on-failure
RestartSec=5

[Install]
WantedBy=multi-user.target
```

After each change to such a file, let systemd read it again:

```sh
sudo systemctl daemon-reload
sudo systemctl restart shop
```

`systemctl cat nginx` shows the file of an installed service. To change one, use
`sudo systemctl edit nginx`; it keeps your changes in a file of their own, so an update doesn't
overwrite them. Write between the two comments at the top, with the heading, such as `[Service]`. What
stands below the second comment is thrown away.

## In scripts

```sh
if systemctl is-active --quiet nginx; then
  echo "nginx is running"
fi
```

## Usual mistakes

- **It works until the next restart of the machine.** The service was started, but never enabled. (`ssh` on newer
  Ubuntu servers says `disabled` and starts all the same: `ssh.socket` does that.)
- **"Interactive authentication required"**, or a question for a password: you've left out `sudo`. Only looking
  works without it.
- **"Unit shop.service could not be found"**: the name is wrong. `systemctl list-unit-files --type=service`
  lists all services that are installed. SSH is called `ssh` on Debian and Ubuntu, `sshd` on Fedora and
  Red Hat.
- **"Unit is masked"**: somebody blocked it on purpose. `sudo systemctl unmask NAME` allows it again.
- **"System has not been booted with systemd"**: you're in a container or on a system without it, such
  as Alpine Linux, which uses `rc-service nginx restart`.
- **`service nginx restart`** is the older form. It still works on many systems and calls `systemctl`.
