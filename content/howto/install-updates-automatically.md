---
title: How do I install security updates automatically?
description: "Switch on unattended-upgrades on Ubuntu and Debian or dnf-automatic on Fedora and Red Hat, test it, restart at night if needed, and know what it leaves out."
category: Programs and the machine
keywords: [unattended-upgrades, automatic updates, security updates, 20auto-upgrades, 50unattended-upgrades, dnf-automatic, dnf5-automatic.timer, automatic reboot, auto update server, disable unattended upgrades, apt automatic upgrade, patch server]
related: [commands/apt, commands/dnf, commands/shutdown, guides/systemd-timers, guides/first-hour-on-a-server, howto/hold-or-downgrade-a-package]
exercises: []
setup: |
  mkdir -p /var/log/unattended-upgrades
  cat > /var/log/unattended-upgrades/unattended-upgrades.log <<'END'
  2026-12-21 06:41:07,212 INFO Starting unattended upgrades script
  2026-12-21 06:41:07,213 INFO Allowed origins are: o=Ubuntu,a=noble, o=Ubuntu,a=noble-security, o=UbuntuESMApps,a=noble-apps-security, o=UbuntuESM,a=noble-infra-security
  2026-12-21 06:41:07,213 INFO Initial blacklist: 
  2026-12-21 06:41:07,214 INFO Initial whitelist (not strict): 
  2026-12-21 06:41:09,870 INFO Packages that will be upgraded: curl libcurl4t64 rsync
  2026-12-21 06:41:09,870 INFO Writing dpkg log to /var/log/unattended-upgrades/unattended-upgrades-dpkg.log
  2026-12-21 06:41:31,502 INFO All upgrades installed
  2026-12-22 06:12:55,031 INFO Starting unattended upgrades script
  2026-12-22 06:12:55,032 INFO Allowed origins are: o=Ubuntu,a=noble, o=Ubuntu,a=noble-security, o=UbuntuESMApps,a=noble-apps-security, o=UbuntuESM,a=noble-infra-security
  2026-12-22 06:12:55,032 INFO Initial blacklist: 
  2026-12-22 06:12:55,033 INFO Initial whitelist (not strict): 
  2026-12-22 06:12:57,418 INFO No packages found that can be upgraded unattended and no pending auto-removals
  2026-12-23 06:31:06,395 INFO Starting unattended upgrades script
  2026-12-23 06:31:06,429 INFO Allowed origins are: o=Ubuntu,a=noble, o=Ubuntu,a=noble-security, o=UbuntuESMApps,a=noble-apps-security, o=UbuntuESM,a=noble-infra-security
  2026-12-23 06:31:06,440 INFO Initial blacklist: 
  2026-12-23 06:31:06,442 INFO Initial whitelist (not strict): 
  2026-12-23 06:31:23,931 INFO Packages that will be upgraded: linux-image-virtual wget
  2026-12-23 06:31:23,940 INFO Writing dpkg log to /var/log/unattended-upgrades/unattended-upgrades-dpkg.log
  2026-12-23 06:32:18,502 INFO All upgrades installed
  2026-12-23 06:32:25,306 WARNING Found /var/run/reboot-required, rebooting
  2026-12-23 06:32:25,531 WARNING Shutdown msg: b"Reboot scheduled for Thu 2026-12-24 04:30:00 UTC, use 'shutdown -c' to cancel."
  END
---

On Ubuntu and Debian:

```sh
sudo apt install unattended-upgrades
sudo dpkg-reconfigure -plow unattended-upgrades
```

Answer the question with "Yes". On an Ubuntu server, it's usually on already. This shows it:

```sh
cat /etc/apt/apt.conf.d/20auto-upgrades
```

```
APT::Periodic::Update-Package-Lists "1";
APT::Periodic::Unattended-Upgrade "1";
```

The first line fetches the lists of packages every day, the second installs the updates. `"0"` means switched off. If it's
still there after you've said "Yes", somebody has edited the file by hand. Correct it by hand too.

To switch it off, run `dpkg-reconfigure` again and answer "No".

This practice machine has neither `apt` nor systemd. The output comes from an Ubuntu server, unless there's a Run button.

## See what it would do

```sh
sudo unattended-upgrade --dry-run -v
```

```
Starting unattended upgrades script
Allowed origins are: o=Ubuntu,a=noble, o=Ubuntu,a=noble-security, …
Initial blacklist:
…
Option --dry-run given, *not* performing real actions
Packages that will be upgraded: wget
…
```

Without `--dry-run`, it does it now. With `--debug` instead of `-v`, you see every step, on hundreds of lines.

Two [timers](/guides/systemd-timers/) do this by themselves. `apt-daily.timer` fetches the lists, and
`apt-daily-upgrade.timer` installs, normally between 6 and 7 in the morning:

```sh
systemctl list-timers 'apt-daily*'
```

## Has it worked?

There's a log, here with three days in it:

```run
cd /var/log/unattended-upgrades
grep -E 'will be upgraded|WARNING|ERROR' unattended-upgrades.log
```

```output
2026-12-21 06:41:09,870 INFO Packages that will be upgraded: curl libcurl4t64 rsync
2026-12-23 06:31:23,931 INFO Packages that will be upgraded: linux-image-virtual wget
2026-12-23 06:32:25,306 WARNING Found /var/run/reboot-required, rebooting
2026-12-23 06:32:25,531 WARNING Shutdown msg: b"Reboot scheduled for Thu 2026-12-24 04:30:00 UTC, use 'shutdown -c' to cancel."
```

On a server you need `sudo` for it. The versions, old and new, are in `/var/log/apt/history.log`.

## Restart by itself at night

A new kernel only counts after a restart. By default nobody does that for you: the file `/var/run/reboot-required` appears, and
[waits for you](/commands/shutdown/#is-a-restart-needed). To let it happen, write a file of your own,
`/etc/apt/apt.conf.d/52my-updates`:

```
Unattended-Upgrade::Automatic-Reboot "true";
Unattended-Upgrade::Automatic-Reboot-Time "04:30";
```

After an update that needs it, the server restarts at the next 4:30, by its own clock, even if somebody is logged in. Without the
second line, it does so at once. Before you switch this on, restart once yourself, and see whether all services come back.

The defaults are in `50unattended-upgrades` in the same folder, with an explanation for each setting. Your own file is read
after it, and an update of the package doesn't touch it. Each line needs its `;` at the end. A mistake here stops `apt`
altogether, so test with `--dry-run`.

## More, or fewer packages

By default, security updates are installed, not every new version. This adds the ordinary updates of Ubuntu, and leaves
the database for you to update by hand:

```
Unattended-Upgrade::Allowed-Origins {
  "${distro_id}:${distro_codename}-updates";
};
Unattended-Upgrade::Package-Blacklist {
  "postgresql";
};
```

The names in the blacklist are regular expressions that are compared with the beginning, so this one also stands for
`postgresql-16`. They then get no security updates either, so don't forget them.

Debian has a list called `Origins-Pattern` instead. There, the line for the ordinary updates is
`"origin=Debian,codename=${distro_codename}-updates";`.

## By mail

```
Unattended-Upgrade::Mail "ada@example.com";
Unattended-Upgrade::MailReport "only-on-error";
```

This needs the command `mail` or `sendmail`, and a server that [can send mail](/howto/send-an-email/). `on-change` writes after each
update as well.

## Fedora and Red Hat

The following is from the documentation of the two programs. Fedora has `dnf` 5:

```sh
sudo dnf install dnf5-plugin-automatic
sudo nano /etc/dnf/automatic.conf
sudo systemctl enable --now dnf5-automatic.timer
```

Red Hat, Rocky and AlmaLinux up to version 10 have `dnf` 4. There the package is called `dnf-automatic`, and the timer
`dnf-automatic.timer`. Both read the same file. By default they only download the updates. These three settings install them.
On Fedora, the file may not exist yet. Then these lines are all it needs:

```ini
[commands]
upgrade_type = security
apply_updates = yes
reboot = when-needed
```

With `upgrade_type = default`, you get all updates. `reboot` is `never` unless you say otherwise, and older versions of
`dnf` 4 don't know this setting. The restart comes five minutes after the update.

If Fedora seems to ignore the file, put it at `/etc/dnf/dnf5-plugins/automatic.conf` as well. Some versions looked for it
there.

## What it doesn't update

- **Programs from other sources**, such as Docker's own repository or a PPA. They have to be added to the allowed origins. In
  `apt-cache policy`, `o=` and `a=` in the lines with `release` are the two names, for example `"Docker:noble"`. Think first: an
  update of Docker stops all containers, and only those with a restart policy come back by themselves.
- **Containers.** The system in the image stays as old as the image: fetch a new one, and start the container again.
- **What you've installed by hand**, in `/usr/local` or `/opt`, or with `pip` and `npm`.
- **Programs that are running** keep the old version until they're restarted. From Ubuntu 24.04 on, most services are restarted
  right after the update, so your site may be gone for a second. For the rest, and on older versions, `sudo needrestart` shows
  which.
- **The next release.** When yours reaches its end, security updates stop, and the log only says that there's nothing to upgrade.
  [`sudo do-release-upgrade`](/howto/upgrade-to-a-new-ubuntu/) takes Ubuntu to the next one. Do that by hand, after a backup.

## Usual mistakes

- **Switched on and forgotten.** Read the log once a month. A full disk or a half-installed package stops all updates.
- **`has conffile prompt and needs to be upgraded manually`** in the log: you've changed a settings file that comes with this package, and
  the new version has another one. Run `sudo apt upgrade`, and decide yourself.
- **Switched off for fear of a bad update.** Security updates for a stable release change as little as possible. A known hole
  that stays open is the greater risk. A [backup](/guides/backups/) helps against both.
- **`Could not get lock /var/lib/dpkg/lock-frontend`** in the morning: that's [this update at work](/errors/could-not-get-lock/).
  Wait until it's done.
