---
title: How do I set the time zone?
description: "Change the time zone of a Linux machine with timedatectl, use another one for a single command, and know what it means for cron."
category: Programs and the machine
keywords: [change timezone linux, timedatectl set-timezone, TZ variable, /etc/localtime, tzdata, UTC server, wrong time, clock one hour off, summer time, timezone docker container, CRON_TZ]
related: [commands/date, guides/dates-and-times, guides/cron, howto/set-a-variable-for-good, howto/is-the-clock-right]
exercises: [what-time-is-it]
setup: |
  allow_sudo
---

```sh
timedatectl list-timezones | grep -i oslo
sudo timedatectl set-timezone Europe/Oslo
```

The first line finds the name, which is a continent and a large city. The second one sets it, at once and for good.
(`timedatectl` belongs to systemd, which this practice machine doesn't have.) Without anything after it, `timedatectl` shows
the result:

```
               Local time: Wed 2026-12-23 12:54:11 CET
           Universal time: Wed 2026-12-23 11:54:11 UTC
                 RTC time: Wed 2026-12-23 11:54:11
                Time zone: Europe/Oslo (CET, +0100)
System clock synchronized: yes
              NTP service: active
          RTC in local TZ: no
```

The clock of the machine isn't touched: Linux always counts in UTC, and the zone only says how to show it. The zone of a city
includes its summer time, so you never change anything in spring or autumn.

## Only for one command, or only for you

The variable `TZ` wins over the setting of the machine:

```run
TZ=Asia/Tokyo date -d '2026-07-02 12:00 UTC'
date -d '2026-07-02 12:00 UTC'
```

```output
Thu Jul  2 21:00:00 JST 2026
Thu Jul  2 12:00:00 UTC 2026
```

With `export TZ=Europe/Oslo` in your `~/.bashrc` on the server, `date`, `ls -l` and `journalctl` show you your own time, and
for everybody else nothing changes.

## Without systemd, and in a container

The setting is a link, `/etc/localtime`, that leads to the file of the zone. You can set it yourself:

```run
sudo ln -sf /usr/share/zoneinfo/Europe/Oslo /etc/localtime
date -d '2026-07-02 12:00 UTC'
readlink /etc/localtime
```

```output
Thu Jul  2 14:00:00 CEST 2026
/usr/share/zoneinfo/Europe/Oslo
```

`ln -s` doesn't check whether the file exists. In small containers the whole folder is often missing: install the package
`tzdata`. A container doesn't take over the zone of the machine around it. `docker run -e TZ=Europe/Oslo …` sets it, and
that needs `tzdata` as well.

## Should a server be on UTC?

Many are, and it saves trouble. When summer time ends, an hour happens twice, and the lines in a log jump back. When it
begins, one is missing. UTC has neither, and you can compare the logs of servers in different countries. Whatever you
choose, choose the same for all of them.

`cron` follows the zone of the machine. On a server on UTC, `0 3 * * *` runs at 3:00 UTC. In Oslo it's 4:00 then in winter,
and 5:00 in summer. If a job has to run at 3:00 in Oslo:

- On Fedora, Red Hat and Arch, put `CRON_TZ=Europe/Oslo` above the line in the crontab. The `cron` of Debian and Ubuntu
  doesn't know it.
- A systemd timer takes the zone at the end: `OnCalendar=*-*-* 03:00 Europe/Oslo`.

After changing the zone, restart the services that write times, or the machine. `cron` notices the new zone by itself, but nginx
and `rsyslog`, for example, go on writing the old time until `sudo systemctl restart nginx rsyslog`.

## Usual mistakes

- **A typing error in `TZ`** gives no error message. You get UTC. On most systems the first part of the name then stands
  in place of the zone: `Thu Jul  2 12:00:00 Europe 2026`.
- **`TZ=UTC+1`** is one hour *behind* UTC. The sign is the other way round here. Use the name of a city.
- **The minutes are wrong, too.** Then it's the clock and not the zone, and `timedatectl` says
  `System clock synchronized: no`. `sudo timedatectl set-ntp true` sets it from the internet. [More about the clock](/howto/is-the-clock-right/)
