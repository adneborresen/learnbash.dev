---
title: "failed because the control process exited with error code"
description: "A service such as nginx didn't start. Where the real reason is written, and the usual ones: a mistake in the settings, a taken port, permissions."
category: Running commands
keywords: ["job for nginx.service failed", "failed (Result: exit-code)", "Main process exited, code=exited", "Control process exited, code=exited", "Start request repeated too quickly", "service could not be found", "service not found", "failed because a timeout was exceeded", "code=exited, status=203/EXEC", "code=exited, status=200/CHDIR", "code=exited, status=217/USER", "service won't start", "status=1/FAILURE"]
related: [commands/systemctl, commands/journalctl, guides/run-a-script-as-a-service, errors/address-already-in-use, guides/website-is-down]
exercises: [port-already-taken, fix-the-config]
---

## What it means

```
$ sudo systemctl restart nginx
Job for nginx.service failed because the control process exited with error code.
See "systemctl status nginx.service" and "journalctl -xeu nginx.service" for details.
```

systemd started the program, and it ended at once with an error. This message is the same for every reason. The program itself has said
more, and the second line tells you where to find it. (This practice machine has no systemd, so the examples can't be run here.)

## Read the first error, not the last line

`systemctl status` shows the state and the newest lines of the log, here without the lines in between:

```
$ sudo systemctl status nginx
     Active: failed (Result: exit-code) since Sun 2025-03-02 09:14:07 UTC; 5s ago

Mar 02 09:14:07 web01 systemd[1]: Starting nginx.service - A high performance web server…
Mar 02 09:14:07 web01 nginx[2100]: 2025/03/02 09:14:07 [emerg] 2100#2100: directive "server_name" is not terminated by ";" in /etc/nginx/sites-enabled/default:48
Mar 02 09:14:07 web01 nginx[2100]: nginx: configuration file /etc/nginx/nginx.conf test failed
Mar 02 09:14:07 web01 systemd[1]: nginx.service: Control process exited, code=exited, status=1/FAILURE
Mar 02 09:14:07 web01 systemd[1]: nginx.service: Failed with result 'exit-code'.
Mar 02 09:14:07 web01 systemd[1]: Failed to start nginx.service - A high performance web server…
```

Look at the name after the machine's, here `web01`. The lines of `systemd` only say that it failed. Those of the program, `nginx`,
say why, and the first of them counts. What follows is mostly a consequence.

Without `sudo`, the lines of the log can be missing. If the reason isn't in this short list any more, read the whole log. `-e` jumps
to its end, and from there you go up:

```sh
sudo journalctl -u nginx -e
```

Some programs write into a file of their own as well: `sudo tail /var/log/nginx/error.log`.

## A mistake in the settings

The usual case after a change. Many programs can check their settings without starting:

| Program | Check |
|---|---|
| nginx | `sudo nginx -t` |
| Apache | `sudo apachectl configtest` |
| SSH server | `sudo sshd -t` |
| HAProxy | `haproxy -c -f /etc/haproxy/haproxy.cfg` |

```
$ sudo nginx -t
2025/03/02 09:14:21 [emerg] 2107#2107: directive "server_name" is not terminated by ";" in /etc/nginx/sites-enabled/default:48
nginx: configuration file /etc/nginx/nginx.conf test failed
```

The number at the end is the line where the program noticed it. The mistake can be a little further up. Here the `;` is missing in line 46,
and 48 is the next one with text.

Make the check a habit **before** you restart. `restart` first stops the program that was still running. `sudo systemctl reload nginx` is
safer: if the new settings are wrong, it only says `Job for nginx.service failed.`, and nginx goes on with the old ones.

## The port is taken

```
nginx: [emerg] bind() to 0.0.0.0:80 failed (98: Address already in use)
```

Another program has the port, often a second web server. `sudo ss -ltnp 'sport = :80'` names it. What to do then is on the page
[Address already in use](/errors/address-already-in-use/).

## Permission denied, or a missing file

```
web01 server[368]: cat: shop.conf: Permission denied
```

Many services run as a user of their own, not as you and not as root. `systemctl show -p User shop` prints the name; if there's none after
the `=`, it's root. Try the same as this user:

```sh
sudo -u shopapp cat /srv/shop/shop.conf
```

Often the file was made with `sudo` and belongs to root. See [Permission denied](/errors/permission-denied/). On Fedora and Red Hat,
[SELinux](/guides/selinux/) can refuse something that looks allowed: `sudo ausearch -m avc -ts recent` shows it.

A full disk also stops many services. `df -h` shows it.

## Your own service

If the program couldn't be started at all, there's no message from it, only a code of systemd. The log often has a line above it that
says more, such as `Changing to the requested working directory failed: No such file or directory`.

| It says | Cause |
|---|---|
| `status=203/EXEC` | The program in `ExecStart=` can't be started: a wrong path, no `x` permission, a folder that the user in `User=` may not enter, or a script with no `#!` in its first line, or a wrong one |
| `status=200/CHDIR` | The folder in `WorkingDirectory=` doesn't exist |
| `status=217/USER` | The user in `User=` doesn't exist |

Numbers from 200 on with a word in capitals behind them are from systemd. Small ones come from the program itself, and systemd only
guesses the word: `status=3/NOTIMPLEMENTED` is just the exit status 3. If it's a script, 127 means that a command wasn't found.

This finds misspelled words in the unit file, and a program that isn't there:

```sh
systemd-analyze verify /etc/systemd/system/shop.service
```

For a simple service, `systemctl start` prints **nothing**, even if the program fails right after the start. So look at `systemctl status shop`
each time. `activating (auto-restart)` is a failure too: systemd is about to try again, and `systemctl --failed` doesn't list it.
[Run a script as a service](/guides/run-a-script-as-a-service/) goes through a unit file line by line.

## Start request repeated too quickly

```
systemd[1]: shop.service: Start request repeated too quickly.
systemd[1]: shop.service: Failed with result 'exit-code'.
```

This isn't the reason. The service was started five times within ten seconds, by `Restart=` or by hand, and systemd gave up. The reason is
further up in the log. After you've repaired it, clear the counter if the service still refuses to start:

```sh
sudo systemctl reset-failed shop
sudo systemctl start shop
```

## Unit … could not be found

```
$ sudo systemctl start ngnix
Failed to start ngnix.service: Unit ngnix.service not found.
$ systemctl status ngnix
Unit ngnix.service could not be found.
```

The name is wrong, or the program isn't installed. `systemctl list-unit-files '*nginx*'` searches for it. The names differ between
systems: Debian and Ubuntu say `apache2` and `ssh`, Fedora and Red Hat `httpd` and `sshd`. A unit file of
your own has to be in `/etc/systemd/system/`, and its name ends in `.service`.

## Usual mistakes

- **Restarting again and again.** It fails in the same way each time, and the first error moves further up in the log.
- **Changed the unit file, but nothing happens.** systemd reads it only after `sudo systemctl daemon-reload`. Then restart.
- **Restarting the SSH server from far away without a check.** Run `sudo sshd -t` first, and keep your connection open until a second one
  works.
- **`failed because a timeout was exceeded`** is different: the program runs, but didn't report in time that it's ready. The log shows what it
  was waiting for.
