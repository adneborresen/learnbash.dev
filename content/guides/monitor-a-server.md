---
title: Watch over a server
description: "What to watch on a Linux server, a small script that sends one message when something breaks or is solved, and who notices when the script itself stops."
category: Work on servers
keywords: [server monitoring, monitor linux server, server alerts, health check script, monitoring script bash, dead man's switch, healthchecks, uptime kuma, netdata, prometheus node_exporter, grafana, get notified when server is down]
related: [howto/send-a-message-when-it-fails, howto/is-the-website-up, howto/check-disk-space-in-a-script, howto/when-does-a-certificate-expire, guides/systemd-timers, guides/backups, guides/server-is-slow, howto/was-my-server-hacked]
exercises: [is-the-site-up, disk-alarm, backup-is-empty, trustworthy-backup]
setup: |
  host_names chat.example
  mkdir -p /srv/www/cgi-bin
  install -o nobody -m 644 /dev/null /srv/www/messages.txt
  cat > /srv/www/cgi-bin/alerts <<'CGI'
  #!/bin/sh
  head -c "${CONTENT_LENGTH:-0}" >> /srv/www/messages.txt
  echo >> /srv/www/messages.txt
  printf 'Content-Type: text/plain\n\nok\n'
  CGI
  chmod 755 /srv/www/cgi-bin/alerts
  start_web_server /srv/www 80
  mkdir -p /srv/shop
  mount -t tmpfs -o size=20M shopdata /srv/shop
  install -d -o learner /var/backups/shop
  head -c 40k /dev/urandom > /var/backups/shop/yesterday.tar.gz
  touch -d '20 hours ago' /var/backups/shop/yesterday.tar.gz
  chown -R learner /srv/shop /var/backups/shop
---

One server doesn't need a big monitoring system. Three small things are enough to begin with:

1. **Another machine** asks every few minutes whether the website answers.
2. **A script on the server** looks at the disk, the services and the backups, and writes to you only when something changes.
3. **A service outside** waits for a sign of life from that script, and writes to you when it doesn't come.

## What to watch

| What | Why | From where |
|---|---|---|
| Does the website answer? | it's what your visitors see | [outside](/howto/is-the-website-up/) |
| How long is the certificate valid? | after its last day, browsers show a warning instead of the website | [outside](/howto/when-does-a-certificate-expire/) |
| Is a disk nearly full? | databases and logs stop, often at night | on the server |
| Has a service failed? | systemd knows, but tells nobody | on the server |
| Is there a new backup? | nobody misses it until it's needed | on the server |
| Does an update wait for a restart? | the old kernel goes on running | on the server (the script knows it on Debian and Ubuntu) |

Leave out what you wouldn't act on. A processor at 100 % for a minute isn't a problem, and after ten messages like that, nobody reads the
eleventh.

The checks from outside have to run on another machine, for example at home, or on a second server. A server that's off can't say so.

## The script

It collects all problems, one per line, and compares them with those of the last time. Only the difference is sent:

```run
cat > watch-server <<'END'
#!/bin/bash
# Checks this server, and reports only what is new or solved.
set -uo pipefail
state=${STATE_DIRECTORY:-$HOME}/problems.txt
touch "$state"

problems() {
  local dir used failed
  for dir in / /srv/shop; do
    used=$(df --output=pcent "$dir" | tr -dc '0-9')
    (( ${used:-100} < 85 )) || echo "disk: $dir is nearly full or not there"
  done
  if [[ -z $(find /var/backups/shop -type f -mmin -1560 -size +10k) ]]; then
    echo "backup: nothing new in /var/backups/shop for 26 hours"
  fi
  if [[ -e /run/reboot-required ]]; then
    echo "updates: waiting for a restart"
  fi
  if [[ -d /run/systemd/system ]]; then
    failed=$(systemctl --failed --plain --no-legend) ||
      echo "service: systemctl gives no answer"
    awk 'NF { print "service: " $1 " has failed" }' <<< "$failed"
  fi
}

before=$(cat "$state")
now=$(problems | sort)
message=$(
  comm -13 <(echo "$before") <(echo "$now") | sed -n 's/^./PROBLEM  &/p'
  comm -23 <(echo "$before") <(echo "$now") | sed -n 's/^./solved   &/p'
)
if [[ -n $message ]]; then
  echo "$message"
  curl -fsS -m 10 --retry 3 -o /dev/null "$ALERT_URL" \
    --data-raw "$HOSTNAME
$message" || exit 1
  echo "$now" > "$state.new" || exit 1
  mv "$state.new" "$state"
fi
if [[ -n ${PING_URL:-} ]]; then
  curl -fsS -m 10 --retry 3 -o /dev/null "$PING_URL"
fi
END
chmod +x watch-server
export ALERT_URL=http://chat.example/cgi-bin/alerts
./watch-server
```

It prints nothing, so all is well. Now a large file fills the disk of the shop, and the check runs twice:

```run
head -c 18M /dev/zero > /srv/shop/import.csv
./watch-server
./watch-server
```

```output
PROBLEM  disk: /srv/shop is nearly full or not there
```

Two checks, one message. Next, the file is gone, but the last backup is too old:

```run
rm /srv/shop/import.csv
touch -d '30 hours ago' /var/backups/shop/*
./watch-server
```

```output
PROBLEM  backup: nothing new in /var/backups/shop for 26 hours
solved   disk: /srv/shop is nearly full or not there
```

And this has arrived in the chat (`chat.example` is a small web server on this practice machine):

```run
curl -s http://chat.example/messages.txt | tail -n 3
```

```output
learnbash
PROBLEM  backup: nothing new in /var/backups/shop for 26 hours
solved   disk: /srv/shop is nearly full or not there
```

What matters in it:

- **`comm`** compares two sorted lists: `-13` shows only what is new, `-23` only what is gone. [`<(…)`](/syntax/process-substitution/) gives
  it a text where it expects a file.
- **It works on a full disk too**, because it compares the lists in memory. In a script that writes the new list into a file first, this file
  would be empty then, and the message would say "solved".
- **The text of a problem must stay the same** as long as the problem does. With "disk at 91 %", "disk at 92 %" would be a new message.
- **The new list is kept only after the message was sent.** When the chat can't be reached, the script stops with an error, and tries again
  the next time.
- **A check that can't look says so.** If the folder isn't there or `systemctl` doesn't answer, that's a problem as well, not silence. For a
  disk that may be missing, add `mountpoint -q /srv/shop || echo "disk: /srv/shop isn't mounted"`: its empty folder is there all the same.
- **`find … -size +10k`** ignores backups that are nearly empty. `-mmin -1560` means "changed in the last 26 hours". Whether a backup is
  any good, only [a restore](/guides/backups/#restore-before-you-have-to) shows.

Change the folders and limits to yours. Which address to use for a chat or a phone, and what to send there, is in
[How do I get a message when my script fails?](/howto/send-a-message-when-it-fails/)

## Every five minutes

This part needs systemd. It was run on Ubuntu 24.04 and 26.04, together with the script above. Give the script a user of its own, and put the
addresses into a file that only root can read, because whoever knows them can write to your chat:

```sh
sudo install -m 755 watch-server /usr/local/bin/watch-server
sudo useradd --system watch
sudo install -m 600 /dev/null /etc/watch-server.env
sudoedit /etc/watch-server.env
```

```ini
ALERT_URL=https://chat.example.com/hooks/your-secret
PING_URL=
```

`/etc/systemd/system/watch-server.service`:

```ini
[Unit]
Description=Look for problems on this server
Wants=network-online.target
After=network-online.target

[Service]
Type=oneshot
User=watch
StateDirectory=watch-server
EnvironmentFile=/etc/watch-server.env
ExecStart=/usr/local/bin/watch-server
```

`/etc/systemd/system/watch-server.timer`:

```ini
[Unit]
Description=Look for problems every 5 minutes

[Timer]
OnBootSec=2min
OnUnitActiveSec=5min

[Install]
WantedBy=timers.target
```

```sh
sudo systemctl daemon-reload
sudo systemctl start watch-server                 # once, by hand
sudo systemctl enable --now watch-server.timer
sudo journalctl -u watch-server -o cat | grep -E '^(PROBLEM|solved)'
```

```
PROBLEM  service: shop-web2.service has failed
solved   service: shop-web2.service has failed
```

`StateDirectory` creates `/var/lib/watch-server` for the list. The user `watch` must be able to look into the folder with the backups, or you
get "nothing new" every time. [systemd timers](/guides/systemd-timers/) explains the two files.

Without systemd, use [cron](/guides/cron/). Two lines in the crontab are enough, and the list is then in the home folder of the user:

```
ALERT_URL=https://chat.example.com/hooks/your-secret
*/5 * * * * /usr/local/bin/watch-server
```

## Who watches the watcher?

When the server is off, or the timer isn't running, the script is silent. That looks exactly like "all is well". So turn it round: the script
reports that it **has run**, and somebody else writes to you when the report is missing. This is called a *dead man's switch*.

[Healthchecks.io](https://healthchecks.io/docs/) is a service for this, and its program is open, so you can also run it on another machine of
your own. You create a check there, say how often it should hear from you ("period", here 5 minutes) and how long it may be late ("grace
time", perhaps 10 minutes), and get a secret address. Put it into `/etc/watch-server.env`:

```ini
PING_URL=https://hc-ping.com/your-uuid
```

The last lines of the script open this address after each check. The same works for every job that has to run, such as the backup at night.
With the exit status at the end of the address, the service also learns whether it went well: 0 is good, everything else is a failure.

```sh
/usr/local/bin/backup-shop
curl -fsS -m 10 --retry 5 -o /dev/null "https://hc-ping.com/your-uuid/$?"
```

(This section follows the documentation of the service. The script was tried with a small web server in its place.)

## When the script is too small

- **[Uptime Kuma](https://github.com/louislam/uptime-kuma)** checks websites, ports and certificates from outside, and shows them on a page in
  the browser. It can also wait for signs of life ("push"). Good for a handful of sites. Run it on a different machine from the one it watches.
- **[Netdata](https://github.com/netdata/netdata)** measures one server every second and draws hundreds of charts, with many alarms already set
  up. Good for the question "why was it slow at three?" Its page is on port 19999: don't open that to the internet.
- **[Prometheus](https://prometheus.io/docs/introduction/overview/) with node_exporter and Grafana**: node_exporter offers the numbers of a
  server, Prometheus collects them from all servers and checks your rules, and Grafana draws the charts. That's for people with many servers,
  and time to look after three more programs.

These descriptions come from the documentation of the projects. Whatever you choose, keep the one check from outside.

## Usual mistakes

- **All checks run on the server itself.** When it goes down, everything is quiet.
- **A message every five minutes for the same problem.** After a day, you mute the chat, and the next problem with it.
- **Nobody has ever seen an alarm.** Try it: stop a service that doesn't matter, or lower the limit for the disk to 1, and wait for the message.
- **The message goes by mail through the server that's broken.** Use a way that doesn't depend on it.
