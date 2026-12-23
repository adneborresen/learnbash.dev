---
title: "sudo: unable to resolve host"
description: The machine doesn't find its own name. sudo still works, but complains and may be slow. One line in /etc/hosts repairs it.
category: Running commands
keywords: ["sudo: unable to resolve host: Name or service not known", "Temporary failure in name resolution", "sudo is slow", "sudo takes a long time", "127.0.1.1", hostnamectl, "change hostname", "hostname: Name or service not known", "/etc/hosts hostname", "WSL unable to resolve host"]
related: [commands/hostname, commands/sudo, errors/could-not-resolve-host, guides/networking-basics]
exercises: [names-and-addresses]
setup: |
  allow_sudo
  hostname web01
  echo web01 > /etc/hostname
  # As sudo is built on Debian and Ubuntu.
  echo 'Defaults fqdn' > /etc/sudoers.d/fqdn
  chmod 440 /etc/sudoers.d/fqdn
---

## What it means

```run
sudo id -un
```

```output
sudo: unable to resolve host web01: Try again
root
```

The command ran all the same: `root` is its answer. The line above is only a complaint. `web01` isn't some server you
wanted to reach, it's the name of the machine you're on, and the machine can't find an address for it. On Debian and
Ubuntu, `sudo` looks that up each time, because its rules can be different for each machine. (The [new
`sudo`](/guides/ubuntu-26-04/) of Ubuntu 26.04 no longer does.)

After the last colon, most systems say `Name or service not known` or `Temporary failure in name resolution` instead of
`Try again`.

## Repair it

Compare the name with the file `/etc/hosts`:

```run
hostname
cat /etc/hosts
```

```output
web01
127.0.0.1	localhost
127.0.1.1	learnbash
::1		ip6-localhost ip6-loopback
```

The machine is called `web01` now, but the file still has its old name. Correct that line, and keep a copy of the file:

```run
sudo sed -i.bak 's/^127\.0\.1\.1.*/127.0.1.1 web01/' /etc/hosts
grep web01 /etc/hosts
sudo id -un
```

```output
sudo: unable to resolve host web01: Try again
127.0.1.1 web01
root
```

The first `sudo` still complains, the next one doesn't. You can also open the file with `sudo nano /etc/hosts`. If it has no
line with `127.0.1.1`, add one:

```sh
echo "127.0.1.1 $(hostname)" | sudo tee -a /etc/hosts
```

`127.0.1.1` always means the machine itself, just like `127.0.0.1`. Debian and Ubuntu use this second address for the
machine's name, so that the first one belongs to `localhost` alone. If your machine has a full name as well, write that one
first: `127.0.1.1 web01.example.com web01`.

## Where it comes from

- **The name was changed.** `sudo hostnamectl set-hostname web01` writes the new name to `/etc/hostname`, but doesn't touch
  `/etc/hosts`. Next time, change `/etc/hosts` first and the name afterwards. (On an Ubuntu server you may never notice: a part
  of systemd, `systemd-resolved`, knows the machine's name and answers without the file.)
- **Somebody has replaced `/etc/hosts`**, and the line got lost.
- **The change is gone after a restart.** On many cloud servers, a program called `cloud-init` writes the file anew. Then the
  first lines of the file say so. It may even write the name that the server had in the beginning. Correct the line with
  `127.0.1.1` in the template that's named there, such as `/etc/cloud/templates/hosts.debian.tmpl`. `manage_etc_hosts: false`
  in `/etc/cloud/cloud.cfg` only helps if your provider doesn't switch it on again.
- **It's a container.** Docker writes the name into `/etc/hosts` itself, but not with `--network host` or `--network none`. Give
  it the line at the start: `docker run --hostname web01 --add-host web01:127.0.1.1 …`. Inside, `sed -i` can't replace this file
  (`Device or resource busy`), but `tee -a` can add to it.
- **It's WSL.** WSL takes the name from Windows and writes `/etc/hosts` at each start. If `/etc/wsl.conf` says
  `generateHosts = false`, it doesn't, and the line is yours to add. For another name, write `hostname = web01` under
  `[network]` in the same file, and type `wsl --shutdown` in Windows.

## Harmless, but slow

If `sudo` takes many seconds before it does anything, it's the same problem. The name isn't in the file, so the machine asks
a name server, and waits for an answer that never comes. The line in `/etc/hosts` helps here too, because the file is read
first.

Other programs want to know the machine's full name as well, such as mail servers and Apache. This shows what they get:

```run
hostname -f
```

```output
web01
```

Without the line, this command fails too, with the same words after the last colon.

## Usual mistakes

- **`sudo tee /etc/hosts` without `-a`**, or `>` in a root shell, replaces the whole file. Then `localhost` is gone, and much
  more stops working. The first line has to be `127.0.0.1 localhost`.
- **A small difference between the two names.** `hostname` and `/etc/hosts` have to agree letter by letter.
- **The public address of the server** in place of `127.0.1.1`. It works until the address changes.
- **`wget: unable to resolve host address`** looks similar, but is about another machine. See [could not resolve
  host](/errors/could-not-resolve-host/).
