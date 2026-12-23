---
title: last
description: Shows who logged in to this machine and when, and when it was restarted, newest first.
category: Permissions and users
keywords: [login history, last login, who logged in, failed logins, lastb, lastlog, reboot history, when was the server restarted, wtmp]
usage: last [OPTION]... [USER|TERMINAL]...
options:
  - flags: ["-n", "--limit"]
    arg: NUMBER
    text: Show only this many lines. The number alone works too, as in -5.
  - flags: ["-F", "--fulltimes"]
    text: Show the complete date and time, with seconds and year.
  - flags: ["-a", "--hostlast"]
    text: Put the address in the last column, where it isn't cut off.
  - flags: ["-i", "--ip"]
    text: Show IP addresses instead of host names.
  - flags: ["-w", "--fullnames"]
    text: Don't cut off long user names and host names.
  - flags: ["-x", "--system"]
    text: Also show when the system was shut down.
  - flags: ["-s", "--since"]
    arg: TIME
    text: Only show logins after this time, such as yesterday or 2026-12-23.
  - flags: ["-t", "--until"]
    arg: TIME
    text: Only show logins before this time.
  - flags: ["-p", "--present"]
    arg: TIME
    text: Show who was logged in at this time.
  - flags: ["-f", "--file"]
    arg: FILE
    text: Read this file instead of /var/log/wtmp, such as /var/log/wtmp.1 for the time before.
related: [commands/who, commands/w, commands/uptime, commands/journalctl, guides/first-hour-on-a-server, howto/was-my-server-hacked]
exercises: []
setup: |
  cat > logins.txt <<'EOF'
  ada      pts/2        203.0.113.25     Sun Mar  2 09:30   still logged in
  ben      pts/1        web02.example.co Sun Mar  2 09:12 - 09:48  (00:36)
  ada      pts/0        203.0.113.25     Sun Mar  2 08:51   still logged in
  ben      pts/0        web02.example.co Sat Mar  1 07:55 - 08:02  (00:07)
  ada      pts/0        198.51.100.77    Fri Feb 28 14:03 - 15:40  (01:37)
  reboot   system boot  6.8.0-52-generic Fri Feb  7 08:29   still running

  wtmp begins Fri Feb  7 08:29:11 2025
  EOF
---

This practice machine keeps no history of logins. The examples come from a server, unless they have a Run button.

## Who has logged in?

```sh
last
```

```
ada      pts/2        203.0.113.25     Sun Mar  2 09:30   still logged in
ben      pts/1        web02.example.co Sun Mar  2 09:12 - 09:48  (00:36)
ada      pts/0        203.0.113.25     Sun Mar  2 08:51   still logged in
ben      pts/0        web02.example.co Sat Mar  1 07:55 - 08:02  (00:07)
ada      pts/0        198.51.100.77    Fri Feb 28 14:03 - 15:40  (01:37)
reboot   system boot  6.8.0-52-generic Fri Feb  7 08:29   still running

wtmp begins Fri Feb  7 08:29:11 2025
```

Each line is one session, the newest first: the user, the terminal, where they came from, the start, the end, and the duration
in hours and minutes. The last line says how far back the history goes.

`last ada` shows only Ada's, `last -5` only the five newest. The list can be long; `last | less` lets you scroll.

## Do you know all of these addresses?

After [a break-in](/howto/was-my-server-hacked/), or when you take over a server, that's the first question. This counts from where Ada came, using the lines
above, saved in `logins.txt`:

```run
awk '$1 == "ada" { print $3 }' logins.txt | sort | uniq -c
```

```output
      1 198.51.100.77
      2 203.0.113.25
```

One address is different. On a server, put `last -i |` in front of `awk` and leave out the file name. Then ask Ada whether that
was her.

Long names are cut off, like `web02.example.co` above. `-w` shows them in full, `-i` shows the IP address.

## When was the server restarted?

```sh
last -x -n 4 reboot shutdown
```

```
reboot   system boot  6.8.0-52-generic Fri Feb  7 08:29   still running
shutdown system down  6.8.0-51-generic Fri Feb  7 08:27 - 08:29  (00:02)
reboot   system boot  6.8.0-51-generic Thu Feb  6 17:21 - 08:27  (15:06)
reboot   system boot  6.8.0-51-generic Sun Jan 12 06:10 - 08:27 (26+02:17)
```

On 7 February somebody restarted it properly: there's a `shutdown` just before the `reboot`. On 6 February there's none, so the
machine crashed or lost its power. Nobody recorded when that was, so the end in the last line is wrong. Until the next proper
restart it even says `still running`, twice in the same list. In the list of logins, sessions from that moment end with `crash`.

## Failed attempts

`lastb` reads the failed logins, and only root may see them:

```sh
sudo lastb -n 3
```

```
test     ssh:notty    198.51.100.77    Sun Mar  2 03:14 - 03:14  (00:00)
admin    ssh:notty    198.51.100.77    Sun Mar  2 03:14 - 03:14  (00:00)
root     ssh:notty    198.51.100.77    Sun Mar  2 03:14 - 03:14  (00:00)
```

On a server that can be reached from the Internet there are thousands. Programs try common names and passwords all day. If you
only allow [logins with a key](/guides/ssh-keys/), they can't succeed ([how to stop them](/howto/stop-password-guessing-on-ssh/)). The list then only
has names that don't exist on this machine.

Here it's more serious: somebody logged in as `ada` from the same address on Friday.

## Who hasn't been here for months?

`last` only knows what its file still contains. The time of each user's last login is kept separately:

```sh
lastlog            # all users with their last login
lslogins -u        # the same and more; also where lastlog no longer exists
```

## Usual mistakes

- **`last: command not found`** on Debian 13 and Ubuntu 26.04. `last`, `lastb` and `lastlog` were removed there, because their
  files can't store dates after 2038. Install the packages `wtmpdb` and `libpam-wtmpdb`: they record the logins from then on, and
  `wtmpdb last` shows them. For earlier ones, look in the log with `sudo journalctl -u ssh`. `sudo lslogins --failed` shows each
  user's last failed login.
- **`cannot open /var/log/wtmp`**: this machine doesn't record logins. That's normal in containers.
- **The history starts this month.** The file is replaced regularly. Look into the one before: `last -f /var/log/wtmp.1`.
- **Taking an empty list as proof.** Commands over `ssh server command`, file copies with `scp` and `sudo` don't appear, and
  somebody with root rights can delete the file. `journalctl` and a copy of the logs on another machine tell more.
- **`gone - no logout`**: the connection broke off, and the end wasn't recorded.
