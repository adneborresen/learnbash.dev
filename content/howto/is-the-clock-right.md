---
title: How do I check that the clock is right?
description: "See whether a Linux machine gets its time from the internet, switch that on, find out why it doesn't work, and set the clock by hand."
category: Programs and the machine
keywords: [ntp, sync time linux, "System clock synchronized: no", wrong time, chrony, chronyc tracking, systemd-timesyncd, timedatectl set-ntp, "Clock skew detected", "is not valid yet", hwclock, time server]
related: [howto/set-the-time-zone, commands/date, errors/failed-to-fetch, errors/ssl-certificate-problem, guides/dates-and-times, commands/journalctl]
exercises: [what-time-is-it]
setup: |
  host_names web01.example
  mkdir -p /srv/www
  echo '<h1>Shop</h1>' > /srv/www/index.html
  start_web_server /srv/www 80
---

```sh
timedatectl
```

```
               Local time: Wed 2026-12-23 20:40:25 UTC
           Universal time: Wed 2026-12-23 20:40:25 UTC
                 RTC time: Wed 2026-12-23 20:40:25
                Time zone: Etc/UTC (UTC, +0000)
System clock synchronized: yes
              NTP service: active
          RTC in local TZ: no
```

Two lines matter. `NTP service: active` means that a program asks other computers for the time. (NTP is the language they use for that.)
`System clock synchronized: yes` means that it got an answer. If that one is `no`, [look here](#it-stays-at-no).

`timedatectl` belongs to systemd, which this practice machine doesn't have. We ran it on Ubuntu servers, 24.04 and 26.04.

If only the hours are wrong and the minutes are right, it's not the clock but [the time zone](/howto/set-the-time-zone/).

## Compare it with another machine

Every web server says in its answer what time it is there, always in UTC. This works without a special program:

```run
curl -sI http://web01.example | grep -i '^date'
date -u
```

```output
Date: …
…
```

(On this practice machine, `web01.example` is the machine itself.) On yours, take `http://archive.ubuntu.com`. A second or two of difference
is normal, because the answer takes a moment. Don't take `https://` for this: if your clock is very wrong, the certificate seems invalid, and
`curl -s` prints nothing. Don't take an address either whose full answer has a line `Age: 3600`: that date is 3600 seconds old.

## Switch it on

```sh
sudo timedatectl set-ntp true
```

It works at once and stays on. If it says `Failed to set ntp: NTP not supported`, install the program for it:

| System | Program | How far is the clock off? |
|---|---|---|
| Ubuntu 24.04 and older, Debian | `systemd-timesyncd` | `timedatectl timesync-status`, line `Offset` |
| Ubuntu since 25.10, Fedora, Red Hat | `chrony` | `chronyc tracking`, line `System time` |

A machine needs only one of them. On Ubuntu, installing one removes the other. A server that was upgraded from 24.04 still has
`systemd-timesyncd`. `ps -e | grep -E 'timesyn|chronyd'` shows which one is running.

## What a wrong clock breaks

- **Secure connections.** Certificates are valid from one date to another:
  [`certificate is not yet valid`](/errors/ssl-certificate-problem/#look-at-the-clock).
- **Updates.** `apt` says [`Release file … is not valid yet`](/errors/failed-to-fetch/#is-not-valid-yet).
- **Logging in with a code from the phone.** The code changes every 30 seconds. If the clock is some minutes wrong, the codes are refused.
- **`make`** compares the times of files: `Clock skew detected. Your build may be incomplete.`
- **Logs and cron jobs.** Lines from two servers can't be compared, and jobs run at the wrong time.

## It stays at "no"

The log says why:

```sh
sudo journalctl -n 5 -u systemd-timesyncd        # Ubuntu 24.04, Debian
sudo journalctl -n 5 -u chrony                   # Ubuntu 26.04. On Fedora and Red Hat: chronyd
```

```
… Timed out waiting for reply from 185.125.190.56:123 (ntp.ubuntu.com).
… Could not connect to 185.125.190.122:4460 (1.ntp.ubuntu.com) : Connection refused
```

It asks, and nobody answers. The usual reason is a firewall. Port 123 with UDP has to be open to the outside. Ubuntu 26.04 asks over a
secured connection, and also needs port 4460 with TCP.

Many companies have a time server of their own instead. This is how to use it:

- **`systemd-timesyncd`:** create the folder `/etc/systemd/timesyncd.conf.d`, and in it a file `office.conf` with the line `[Time]`, and
  below it `NTP=ntp.example.com`. Then run `sudo systemctl restart systemd-timesyncd`.
- **`chrony` on Ubuntu:** write `server ntp.example.com iburst` into `/etc/chrony/sources.d/office.sources`. As long as Ubuntu's own servers
  were in the list too, `chrony` didn't use ours. So take their file out of the way, and load the list again:

```sh
cd /etc/chrony/sources.d
sudo mv ubuntu-ntp-pools.sources ubuntu-ntp-pools.off
sudo chronyc reload sources
chronyc sources
```

In the list, `^*` marks the server that sets the clock, and `^?` one that hasn't answered. On Fedora and Red Hat, the line with `server`
goes into `/etc/chrony.conf`.

## Set it by hand

This is for a machine without a network. If a database runs on it, stop that first: it may not cope with a time that jumps back.

```sh
sudo timedatectl set-ntp false
sudo timedatectl set-time '2026-12-23 20:40'
```

`set-time` takes your local time. While the automatic one is on, it refuses:
`Failed to set time: Automatic time synchronization is enabled`. Switch that on again afterwards with `set-ntp true`.

## The second clock, and Windows

A computer also has a small clock with a battery, which goes on while it's off: `RTC time`. Linux reads it at the start, and corrects it now
and then. If the time is wrong by some hours after you've used Windows, that's because Windows keeps this clock in local time. [How to make
both agree](/guides/install-linux/#next-to-windows). If it's wrong by years after every start, the battery is empty.

## Virtual machines and containers

- **A virtual machine that was paused** goes on at the time where it stopped. We paused one for 90 seconds. Its clock was 90 seconds slow,
  `timedatectl` still said `synchronized: yes`, and after three minutes nothing had changed. Only a [comparison with another
  machine](#compare-it-with-another-machine) shows it. A restart of the program sets the clock at once: `sudo systemctl restart chrony`, or
  `systemd-timesyncd`.
- **A container** has no clock of its own. It uses that of the machine around it, and can't change it: `date: cannot set date`. Correct the
  time there.

## Usual mistakes

- **`sudo date -s` while the automatic time is on.** On Ubuntu 24.04, our change was gone after a few seconds. On 26.04, `chrony` corrected it
  so slowly that the clock would have been wrong for days. `sudo systemctl restart chrony` set it right at once.
- **`Command requires systemd-timesyncd.service, but it is not available`** after `timedatectl timesync-status`: this machine has `chrony`.
  Use `chronyc tracking`.
- **`ntpdate`**, from old guides, isn't installed any more. `set-ntp true` does its work.
