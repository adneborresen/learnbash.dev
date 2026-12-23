---
title: systemctl
description: Starts, stops and checks services such as web servers and databases, on systems with systemd.
category: Disk and system
keywords: [start service, restart service, service status, enable at boot, stop service, systemd, unit file, failed service]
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
`systemctl` is how you talk to it. It isn't on this practice machine, so you can't try these here.

## Is it running?

```sh
systemctl status nginx
```

```
● nginx.service - A high performance web server and a reverse proxy server
     Loaded: loaded (/usr/lib/systemd/system/nginx.service; enabled; preset: enabled)
     Active: active (running) since Sun 2025-03-02 08:12:03 UTC; 3 days ago
   Main PID: 812 (nginx)
      Tasks: 3 (limit: 4613)
     Memory: 5.4M
     CGroup: /system.slice/nginx.service
             ├─812 "nginx: master process /usr/sbin/nginx"
             └─813 "nginx: worker process"

Mar 02 08:12:03 web01 systemd[1]: Started nginx.service.
```

Two lines matter most:

- **Active** says what it's doing now: `active (running)`, `inactive (dead)` for stopped, or `failed`.
- **Loaded** says in the middle whether it starts with the system: `enabled` or `disabled`.

The last lines are its newest messages. If it opens page by page, `q` closes it.

## Start, stop, restart

```sh
sudo systemctl start nginx
sudo systemctl stop nginx
sudo systemctl restart nginx
sudo systemctl reload nginx
```

`restart` stops the service and starts it again, which breaks off connections. `reload` only reads the
settings again; not every service can do it. None of them prints anything when it works, so look at
`status` afterwards.

Check the settings before you restart. A mistake in them means the service stops and doesn't come
back. Many programs have a test: `sudo nginx -t`, `sudo apachectl configtest`, `sudo sshd -t`.

## Start it with the system

Starting now and starting at every boot are two different things:

```sh
sudo systemctl enable nginx          # at every boot, from the next one on
sudo systemctl enable --now nginx    # and also right now
sudo systemctl disable --now nginx   # neither
```

## What has failed?

```sh
systemctl --failed
```

```
  UNIT         LOAD   ACTIVE SUB    DESCRIPTION
● shop.service loaded failed failed Shop web application
```

Then read why: `sudo journalctl -u shop -n 50`.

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
overwrite them.

## In scripts

```sh
if systemctl is-active --quiet nginx; then
  echo "nginx is running"
fi
```

## Usual mistakes

- **It works until the next restart of the machine.** The service was started, but never enabled.
- **"Unit shop.service could not be found"**: the name is wrong. `systemctl list-unit-files --type=service`
  lists all services that are installed. SSH is called `ssh` on Debian and Ubuntu, `sshd` on Fedora and
  Red Hat.
- **"Unit is masked"**: somebody blocked it on purpose. `sudo systemctl unmask NAME` allows it again.
- **"System has not been booted with systemd"**: you're in a container or on a system without it, such
  as Alpine Linux, which uses `rc-service nginx restart`.
- **`service nginx restart`** is the older form. It still works on many systems and calls `systemctl`.
