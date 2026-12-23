---
title: "Could not get lock /var/lib/dpkg/lock-frontend"
description: Another program is installing something right now, often the automatic update. Wait for it, and don't delete the lock file.
category: Running commands
keywords: ["E: Could not get lock /var/lib/dpkg/lock", "E: Could not get lock /var/lib/apt/lists/lock", "Unable to acquire the dpkg frontend lock", "is another process using it?", "Waiting for cache lock", "held by process unattended-upgr", "dpkg was interrupted", "Unable to lock directory /var/lib/apt/lists/", "apt lock ansible"]
related: [commands/apt, guides/package-managers, errors/unable-to-locate-package, commands/flock, guides/first-hour-on-a-server]
exercises: []
---

## What it means

```
$ sudo apt-get install htop
E: Could not get lock /var/lib/dpkg/lock-frontend. It is held by process 4711 (unattended-upgr)
E: Unable to acquire the dpkg frontend lock (/var/lib/dpkg/lock-frontend), is another process using it?
```

Only one program at a time may install packages, otherwise they would mix up each other's work. Another one is at it now.
Its name is at the end of the first line: `unattended-upgr` is the automatic security update of Ubuntu and Debian. It often
runs shortly after the machine has started. (This practice machine has no `apt`, so you can't try the `apt` commands here.)

## Wait

Usually it's done after a few minutes. In a terminal, `apt` waits by itself and goes on when it's its turn. In a script,
it gives up after two minutes:

```
Waiting for cache lock: Could not get lock /var/lib/dpkg/lock-frontend. It is held by process 4711 (unattended-upgr)
```

`apt-get` gives up at once. Tell it how long to wait, in seconds. That's also the right way in a script:

```sh
sudo apt-get -o DPkg::Lock::Timeout=300 install -y htop
```

`apt-get update` uses another lock, `/var/lib/apt/lists/lock`, and doesn't wait for that. Try it again a little later.

## See what it's doing

Use the number from the message:

```sh
ps -o pid,user,etime,args -p 4711
sudo tail /var/log/dpkg.log
```

`etime` is how long it has been running. If new lines appear in the log, it's working.

| Name | What it is |
|---|---|
| `unattended-upgr` | The automatic update |
| `packagekitd` | The software centre of the desktop |
| `apt`, `apt-get`, `dpkg` | Somebody installs something by hand, or a script does |
| `aptitude`, `synaptic` | Another tool for packages is open. Close it |

`apt` in the list may be your own. Look at your other terminals: perhaps one of them is waiting for an answer to a question,
or you stopped it with <kbd>Ctrl</kbd>+<kbd>Z</kbd>. Then `fg` brings it back.

## It really hangs

If the same program has been there for an hour and the log hasn't changed, end it. Use a plain `kill`, not `kill -9`, so
that it can finish the step it's working on:

```sh
sudo kill 4711
```

An installation that was interrupted leaves packages half finished. This completes them:

```sh
sudo dpkg --configure -a
sudo apt --fix-broken install
```

Run these also when `apt` says `dpkg was interrupted, you must manually run 'sudo dpkg --configure -a'`.

## Why not delete the lock file?

Many pages on the web say `sudo rm /var/lib/dpkg/lock`. It doesn't do what it seems to. The file is always there, also when
nobody installs anything. What counts is that a running program *holds* it, and that ends with the program. You can try this
with `flock`, which works the same way:

```run
touch install.lock
flock -n install.lock echo "nobody holds it"
flock install.lock sleep 5 &
sleep 1
flock -n install.lock echo "nobody holds it" || echo "somebody holds it"
```

```output
nobody holds it
[1] …
somebody holds it
```

So an old file never blocks you. And if somebody holds it, deleting makes the new `apt` create another file and start while
the first is still writing. That can damage the list of installed packages, which is hard to repair.

## With "Permission denied", or "are you root?"

```
E: Could not open lock file /var/lib/dpkg/lock-frontend - open (13: Permission denied)
E: Unable to acquire the dpkg frontend lock (/var/lib/dpkg/lock-frontend), are you root?
```

This isn't about another program. `sudo` is missing.

## When a server is set up by a script

A new server in a cloud is still setting itself up when you can log in for the first time, and may install updates at the
moment when your script wants to install something. On most of them, `cloud-init` does the setting up. Wait until it's
done, and for the lock as well:

```sh
cloud-init status --wait
sudo apt-get -o DPkg::Lock::Timeout=300 install -y nginx
```

In Ansible, the module `apt` has `lock_timeout: 300` for this.

The other package managers have the same rule. `dnf` waits and says `Waiting for process with pid … to finish`. `pacman`
says `unable to lock database`; there, a lock file really can stay behind after a crash.
