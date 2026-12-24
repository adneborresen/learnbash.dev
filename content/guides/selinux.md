---
title: "SELinux: when permissions are right and it's still denied"
description: "Find out whether SELinux is the reason for Permission denied, and fix it with restorecon, semanage or setsebool instead of switching it off. With AppArmor."
category: Work on servers
keywords: [selinux permission denied, disable selinux, setenforce 0, restorecon, semanage fcontext, setsebool, audit2why, avc denied, httpd_can_network_connect, 403 forbidden after mv, apparmor denied, nginx 13 permission denied]
related: [errors/permission-denied, guides/permissions, commands/firewall-cmd, commands/journalctl, guides/host-a-website]
exercises: []
---

The [permissions](/guides/permissions/) of a file say what a *user* may do. SELinux also says what a *program* may do.
A web server may read websites and its own settings, but not your home folder: not as root, and not even after
`chmod 777`. If SELinux says no, the program gets the same `Permission denied` as always, and nothing in the message
points to the real reason.

It's on by default on Fedora, Red Hat, Rocky and Alma. Three lines solve the most common case there: files were moved to
a website, and visitors see `403 Forbidden`.

```sh
getenforce                             # Enforcing: SELinux is on
sudo ausearch -m avc -ts recent        # what did it refuse in the last ten minutes?
sudo restorecon -Rv /var/www/html      # give these files the labels they should have
```

Ubuntu and Debian use AppArmor for the same purpose, [see below](#apparmor-on-ubuntu-and-debian). SUSE has changed
from AppArmor to SELinux with version 16.

This practice machine has neither. The output comes from an Ubuntu server on which SELinux and nginx were installed
for this page. The commands are the same on Red Hat; some labels and ports in the lists are different.

## Is it really SELinux?

`getenforce` answers with one of three words:

| Answer | Means |
|---|---|
| `Enforcing` | SELinux is on and refuses things |
| `Permissive` | it only writes down what it would refuse |
| `Disabled` | it's off, so the reason is somewhere else |

What it refuses is in `/var/log/audit/audit.log`, and `ausearch` finds it there. In this example, the web server doesn't
deliver a page, although everybody may read the file. Visitors see `403 Forbidden`, or, with some settings of nginx,
`404 Not Found`:

```sh
sudo ausearch -m avc -ts recent
```

```
…
type=AVC msg=audit(1798031560.814:208): avc:  denied  { getattr } for  pid=657 comm="nginx"
path="/var/www/html/sale.html" … scontext=system_u:system_r:httpd_t:s0
tcontext=unconfined_u:object_r:user_home_t:s0 tclass=file permissive=0
```

This is one long line. Read it as a sentence: the program `nginx` (`comm`), running as `httpd_t` (`scontext`), was
refused `getattr`, a look at the file `/var/www/html/sale.html` (`path`), because that has the label `user_home_t`
(`tcontext`). If there are many such lines, `-c nginx` shows only those of one program. On Fedora and Red Hat,
`sudo journalctl -t setroubleshoot` says the same in whole sentences, if the package `setroubleshoot-server` is
installed.

If you aren't sure, switch it to permissive for a minute, try again, and switch it back on:

```sh
sudo setenforce 0
curl -I http://localhost/sale.html
sudo setenforce 1
```

Does it still not work? Then it isn't SELinux: look at the [permissions](/errors/permission-denied/). Does it work
now? Then you know the reason, but **`setenforce 0` isn't the solution**. It takes the protection away from the whole
server.

Some refusals don't get into the log, because they're usually harmless. If it works with `setenforce 0`, and
`ausearch` finds nothing, `sudo semodule -DB` makes SELinux write down everything. `sudo semodule -B` ends that.

## Labels

Every file and every process has a label. `-Z` shows it:

```sh
ls -Z /var/www/html
ps -eZ | grep nginx
```

```
unconfined_u:object_r:httpd_sys_content_t:s0 about.html
        unconfined_u:object_r:user_home_t:s0 sale.html
system_u:system_r:httpd_t:s0        652 ?        00:00:00 nginx
…
```

Only the third part matters here, the type, which ends in `_t`. The rules say which type of process may do what with
which type of file: `httpd_t` is a web server, nginx as well as Apache, and may read `httpd_sys_content_t`, the files
of websites. There's no rule for `httpd_t` and `user_home_t`, the files in home folders. What no rule allows is
refused. (A dot behind the permissions in `ls -l`, as in `-rw-r--r--.`, only says that the file has a label.)

So the question is always: is the **label** wrong, or is something allowed only after you **switch it on**?

## The label is wrong

`sale.html` was written in the home folder and then moved. That's the usual way to get a wrong label:

- **`cp`** makes a new file, which gets the label of the folder it's in. This is right.
- **`mv`** takes the file as it is, with its old label. So does `cp -a`.

The system knows which label belongs to which path. `restorecon` puts it back:

```sh
sudo restorecon -Rv /var/www/html
```

```
Relabeled /var/www/html/sale.html from unconfined_u:object_r:user_home_t:s0 to unconfined_u:object_r:httpd_sys_content_t:s0
```

`-R` goes through the whole folder, and `-v` shows what it changed. With `-n` as well, it only shows what it would do.
`sudo mv -Z` gives the right label at once.

## The folder is in an unusual place

`restorecon` can't know that `/srv/shop` is a website. Tell it, then let it work:

```sh
sudo semanage fcontext -a -t httpd_sys_content_t '/srv/shop(/.*)?'
sudo restorecon -Rv /srv/shop
```

```
Relabeled /srv/shop from unconfined_u:object_r:var_t:s0 to unconfined_u:object_r:httpd_sys_content_t:s0
Relabeled /srv/shop/index.html from unconfined_u:object_r:var_t:s0 to unconfined_u:object_r:httpd_sys_content_t:s0
```

`(/.*)?` means the folder itself and everything in it. Keep the quotes. The first line only writes down the rule, the
second changes the files. A folder that the website writes to, for uploads, needs `httpd_sys_rw_content_t` instead.
`sudo semanage fcontext -l -C` lists the rules you added.

If `semanage` isn't there: `sudo dnf install policycoreutils-python-utils`.

## It's a switch

Some things are forbidden until you allow them, for example that the web server connects to another program. The
website answers `502 Bad Gateway`, and nginx writes into `/var/log/nginx/error.log`:

```
connect() to 127.0.0.1:3000 failed (13: Permission denied) while connecting to upstream
```

For this there are switches, called *booleans*. `audit2why` explains what's in the log and names the right one:

```sh
sudo ausearch -m avc -ts recent | audit2why
```

```
…
        Was caused by:
        The boolean httpd_can_network_connect was set incorrectly.
        Description:
        Allow httpd to can network connect

        Allow access by executing:
        # setsebool -P httpd_can_network_connect 1
```

```sh
sudo setsebool -P httpd_can_network_connect on
```

`-P` keeps it after a restart. `getsebool -a | grep httpd` lists all switches for web servers, and
`sudo semanage boolean -l | grep httpd` says what they do. Take the smallest that's enough: for a database,
`httpd_can_network_connect_db` instead of the whole network.

Read what it suggests before you type it. For the file that was moved, `audit2why` offers a switch that lets the web
server read home folders. That would work, but the label was the mistake.

## A program on an unusual port

Ports have labels too. A web server that has to listen at port 8090 doesn't start:

```
nginx: [emerg] bind() to 0.0.0.0:8090 failed (13: Permission denied)
```

`sudo nginx -t` finds nothing wrong, because you start that yourself, and SELinux only limits the service. Add the
port to those of web servers:

```sh
sudo semanage port -l | grep '^http_port_t'
sudo semanage port -a -t http_port_t -p tcp 8090
```

```
http_port_t                    tcp      80, 443, 488, 8008, 8009, 8443, 8448
```

If it says `Port tcp/8081 already defined`, the port belongs to another type. Then write `-m` instead of `-a`. For SSH
on another port, the type is `ssh_port_t`. The [firewall](/commands/firewall-cmd/) has to let the port in as well.

## Containers

A container may only touch files that were made for containers. A folder from your machine needs `:Z`, which changes
its label:

```sh
podman run --rm -v /srv/shop-data:/data:Z docker.io/library/alpine ls /data
```

`:Z` is for this container alone, `:z` for several that share the folder. Never do that with `/home`, `/etc` or
another folder that the system uses: it gives everything in it a new label, and other programs can't use it any more.

## None of this fits

Then the program does something that nobody thought of when the rules were written. First, look for its manual page or
its documentation, which often names a type or a switch. If there's nothing, `audit2allow` makes a rule of your own
from the log:

```sh
sudo ausearch -m avc -ts recent -c nginx | audit2allow -M shop
cat shop.te
sudo semodule -i shop.pp
```

Read `shop.te` before the last line. It allows exactly what was refused, whether that was a good idea or not.
`sudo semodule -r shop` removes the rule again. Often
the next refusal follows, because the program now gets one step further. To collect them all at once, let only this
service run without limits for a while: `sudo semanage permissive -a httpd_t`, and at the end `-d` instead of `-a`.

## Why not switch it off?

Because it's for the day when the website has a security hole. An attacker who can run commands through it is still
`httpd_t`: no passwords from `/etc/shadow`, no SSH keys, no database files, no program waiting at a port of its own.
The permissions alone wouldn't stop all of that.

And because the way back is long. While SELinux is off, new files get no label, and afterwards the system may not even
start properly. Every file has to be labelled anew. To switch it on again, write `SELINUX=permissive` into
`/etc/selinux/config` (and take `selinux=0` out of the kernel's options, if somebody put it there), then:

```sh
sudo fixfiles -F onboot
sudo reboot
```

`onboot` creates the file `/.autorelabel`. The next start sees it and goes through all files, which takes minutes, on
large disks much longer. Then the machine restarts once more. Don't interrupt it. When `ausearch` shows nothing
surprising after that, change the file to `SELINUX=enforcing` and restart.

## AppArmor on Ubuntu and Debian

AppArmor has the same purpose, but no labels. For some programs there's a file in `/etc/apparmor.d`, a *profile*, with
the paths that this program may use. Programs without a profile aren't limited. Here's one that is, and `sudo` doesn't
help:

```sh
sudo tcpdump -c 1 -w /srv/friday.dump
sudo journalctl -k --since '-10 min' | grep 'apparmor="DENIED"'
```

```
tcpdump: /srv/friday.dump: Permission denied
Dec 23 12:48:31 web01 kernel: audit: … apparmor="DENIED" operation="mknod" class="file"
profile="tcpdump" name="/srv/friday.dump" … requested_mask="c" denied_mask="c" …
```

`sudo aa-status` lists the profiles, and which of them are in force (`enforce`) or only write down what they'd refuse
(`complain`). To find out whether AppArmor is the reason, change the one profile. The command is in the package
`apparmor-utils`:

```sh
sudo aa-complain tcpdump
sudo aa-enforce tcpdump      # back again
```

The solution is a line in the file for your own additions, below `/etc/apparmor.d/local/`. Then load the profile
again:

```sh
echo '/srv/*.dump rw,' | sudo tee -a /etc/apparmor.d/local/usr.bin.tcpdump
sudo apparmor_parser -r /etc/apparmor.d/usr.bin.tcpdump
```

The comma at the end belongs to it. The most common case on Ubuntu servers is MySQL, after its data was moved to
another disk: the profile only knows `/var/lib/mysql`.

If `journalctl -k` shows nothing, `auditd` may be installed. Then the messages are in `/var/log/audit/audit.log`.

## Usual mistakes

- **`chmod 777`.** It changes nothing for SELinux, and opens the file to every user. Undo it.
- **`setenforce 0`, and never back.** It lasts until the next restart. Then the problem returns, when nobody remembers
  it.
- **`chcon` as a solution.** It changes the label at once, but the system doesn't know about it: the next `restorecon`
  takes it back. Use `semanage fcontext`.
- **`setsebool` without `-P`**: it works until the restart.
- **`semanage fcontext` without `restorecon`**: the rule is there, the files are as before.
- **`<no matches>` in a cron job**, or in `ssh web01 'sudo ausearch …'`: there, `ausearch` reads from its input instead of
  the log. Add `--input-logs`.
- **"It works when I start it by hand."** Your own shell isn't limited, a service is. That fits SELinux, but look at the
  other differences as well: a service often runs as another user and in another folder.
- **Nobody can log in after the root password was reset from the boot menu.** The new `/etc/shadow` has no label, because
  SELinux wasn't running yet. Before you leave that shell: `touch /.autorelabel`.
