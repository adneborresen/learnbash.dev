---
title: sysctl
description: Shows and changes the settings of the running kernel, such as swappiness or IP forwarding, until the next restart or for good.
category: Disk and system
keywords: [kernel parameters, kernel settings, "/etc/sysctl.conf", "/etc/sysctl.d", "/proc/sys", ip forwarding, ip_forward, swappiness, max_user_watches, "permission denied on key", kernel tuning, sysctl permanent]
usage: sysctl [OPTION]... [NAME[=VALUE]]...
options:
  - flags: ["-a", "--all"]
    text: Show all settings with their values.
  - flags: ["-n", "--values"]
    text: Print only the value, without the name.
  - flags: ["-w", "--write"]
    text: Take every argument as a change, and complain about one without an equals sign.
  - flags: ["-p", "--load"]
    arg: FILE
    text: Read the settings from this file and put them in force now; without a name, from /etc/sysctl.conf.
  - flags: ["--system"]
    text: Read the settings from all files in /etc/sysctl.d, /usr/lib/sysctl.d and similar folders, and then from /etc/sysctl.conf.
  - flags: ["-r", "--pattern"]
    arg: PATTERN
    text: Only the settings whose name fits this regular expression.
  - flags: ["-e", "--ignore"]
    text: Say nothing about names that the kernel doesn't know.
  - flags: ["-q", "--quiet"]
    text: Do not print the values that were set.
related: [howto/add-swap, errors/too-many-open-files, guides/wireguard, commands/ulimit, commands/tee, guides/how-linux-starts, howto/use-port-80-without-root, commands/modprobe]
exercises: []
setup: |
  allow_sudo
---

## Read a setting

The kernel, the core of Linux, has several hundred settings that can be changed while it runs. Each has a name with dots:

```run
sysctl vm.swappiness
```

```output
vm.swappiness = 60
```

`-n` prints only the value, for scripts. Reading needs no `sudo`. If you don't know the whole name, search all of them:

```run
sysctl -a 2> /dev/null | grep watches
```

```output
fs.epoll.max_user_watches = …
fs.inotify.max_user_watches = 8192
user.max_inotify_watches = 8192
```

A few can be read only by root. `2> /dev/null` hides the messages about them.

## Change it until the next restart

```run
sudo sysctl vm.swappiness=10
```

```output
vm.swappiness = 10
```

No spaces around the `=`. The change works at once, and it's gone after a restart. That's good for trying something out: if it was a
mistake, a restart brings the old value back. Note the old value first all the same.

Many instructions write `sysctl -w`. For one setting it makes no difference.

## Change it for good

Write the setting into a file of your own in `/etc/sysctl.d`. The name must end in `.conf`:

```run
echo 'vm.swappiness = 10' | sudo tee /etc/sysctl.d/60-shop.conf
sudo sysctl -p /etc/sysctl.d/60-shop.conf
```

```output
vm.swappiness = 10
vm.swappiness = 10
```

The first line is from `tee`, which repeats what it writes. The second is from `sysctl -p`, which puts the file in force now. At every
start, the system reads it by itself. In these files, spaces around the `=` are allowed, and lines with `#` are comments. Write down
why you changed something. If you delete the file, the old value comes back only with the next restart.

## Which file counts?

`sudo sysctl --system` reads all files again, as at a start, and shows them in their order:

```sh
sudo sysctl --system | grep -E 'Applying|swappiness'
```

They are sorted by name, no matter which folder they are in. If a setting is in two files, the **last** one counts.

- **Don't use `/etc/sysctl.conf` any more**, although many instructions do. Debian 13 and Ubuntu 26.04 don't read it at the start.
  `sysctl --system` and `sysctl -p` still do, so everything looks right until the next restart. Older systems read it at the very end.
- `/usr/lib/sysctl.d` belongs to the packages. Don't edit those files. A file with the same name in `/etc/sysctl.d` replaces one.
- `9-shop.conf` comes *after* `60-shop.conf`, because names are compared letter by letter. Use two digits everywhere.

Does a setting have another value than you expect? This finds everybody who sets it:

```run
grep -rs swappiness /etc/sysctl.conf /etc/sysctl.d /run/sysctl.d /usr/lib/sysctl.d
```

```output
/etc/sysctl.d/60-shop.conf:vm.swappiness = 10
```

## The ones people need

| Setting | What it does | When to change it |
|---|---|---|
| `net.ipv4.ip_forward` | `1`: pass packets on from one network to another | The machine is a router or a [VPN server](/guides/wireguard/). Docker switches it on itself |
| `vm.swappiness` | How early the kernel moves memory to the [swap](/howto/add-swap/). Normally 60 | 10 for a database server, so that it swaps later |
| `fs.inotify.max_user_watches` | How many files one user's programs may [watch for changes](/howto/react-when-a-file-changes/) | An editor or a sync program says that it can't watch all files |
| `net.core.somaxconn` | How many new connections may wait until a program accepts them. 4096, before Linux 5.4 only 128 | A busy server with an old kernel. The program must ask for more too |
| `vm.overcommit_memory` | `1`: always promise programs the memory they ask for. Normally `0`, a rough check | Redis asks for `1` in its log |

**Don't copy long "tuning" lists from the internet.** Many are from the time of much older kernels, and make things worse today. Change
one setting, for a reason that you can name: a message in a log, or the documentation of a program. Then look whether it helped.

## The files behind it

Every setting is a file under `/proc/sys`. The dots become slashes:

```run
cat /proc/sys/vm/swappiness
```

```output
10
```

So you can also read and write without `sysctl`, for example in a small container. There's a trap when you write:

```run
sudo echo 20 > /proc/sys/vm/swappiness
echo 20 | sudo tee /proc/sys/vm/swappiness
```

```output
-bash: /proc/sys/vm/swappiness: Permission denied
20
```

In the first line, `sudo` is only for `echo`. The file is opened by your own shell, before that, without root rights. In the second,
[`tee`](/commands/tee/) runs as root and opens the file itself.

## Usual mistakes

- **`permission denied on key "vm.swappiness"`**: `sudo` is missing. The line `vm.swappiness = 10` appears all the same, but nothing was
  changed.
- **`cannot stat /proc/sys/vm/swapiness: No such file or directory`**: there's no setting with this name. Usually it's a typing mistake
  (here, a `p` is missing). Or it belongs to a part of the kernel that isn't loaded yet.
- **A typing mistake in a file, and no message.** `sysctl --system` skips unknown names without a word. `sysctl -p` with the name of the
  file tells you, so check a new file that way. After a start, `sudo journalctl -b -u systemd-sysctl` shows it too.
- **`Invalid argument`**: the name is right, but the kernel doesn't accept the value, such as `ten` or 900 for `vm.swappiness`.
- **`invalid syntax, continuing...`**: a line in a file has no `=`. Or you typed spaces around the `=` after `sysctl -w`.
- **`cannot stat /proc/sys/10: No such file or directory`**: again spaces around the `=`. Leave them out on the command line.
- **`Read-only file system`** in a container: these settings belong to the machine outside. Change them there. For some of the network
  settings, `docker run --sysctl net.core.somaxconn=1024 …` works.
- **On a Mac**, `sysctl` exists too, but with other names, for example `sysctl -n hw.ncpu` for the number of processors.
