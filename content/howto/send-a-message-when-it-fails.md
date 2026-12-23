---
title: How do I get a message when my script fails?
description: Let a script report its own failure to a chat or by mail with a trap on EXIT, and notice when it didn't run at all.
category: Inside a script
keywords: [notify on error, alert, email when script fails, slack message from script, webhook, cron error mail, notification, trap exit, healthcheck, monitoring]
related: [syntax/trap, guides/cron, howto/write-a-log, howto/send-json-with-curl, howto/try-again-when-it-fails, guides/monitor-a-server]
exercises: [clean-up-after-yourself, say-when-it-fails]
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
---

```sh
notify() {
  local status=$?
  if (( status != 0 )); then
    curl -fsS -m 10 --retry 3 -o /dev/null "$alert_url" \
      -d "${0##*/} on $HOSTNAME failed with status $status" || true
  fi
}
trap notify EXIT
trap 'exit 143' TERM
```

`trap notify EXIT` runs the function when the script ends, also after an error. `$?` is the status it ends with,
and 0 means success, so then there's no message. `curl` sends the text to an address that passes it on to
a chat or a phone. `|| true` makes sure that a problem with the message doesn't hide the real one.

```run
cat > backup.sh <<'END'
#!/bin/bash
set -euo pipefail
alert_url=http://chat.example/cgi-bin/alerts
notify() {
  local status=$?
  if (( status != 0 )); then
    curl -fsS -m 10 --retry 3 -o /dev/null "$alert_url" \
      -d "${0##*/} on $HOSTNAME failed with status $status" || true
  fi
}
trap notify EXIT
trap 'exit 143' TERM

cp photos/*.jpg /srv/backup/
echo "backup finished"
END
bash backup.sh; echo "exit status: $?"
curl -s http://chat.example/messages.txt
```

```output
cp: cannot stat 'photos/*.jpg': No such file or directory
exit status: 1
backup.sh on learnbash failed with status 1
```

`chat.example` is a small web server on this practice machine that writes down what it gets. The script needs
`set -e`, or checks of its own: without them it would go on after the failed `cp` and end with 0.

The line with `TERM` is for the case that somebody stops the script with `kill`, or the server is shut down.
Without it, `$?` can still be 0 then, and no message is sent. Bash gets to it as soon as the command that's
running has ended.

## Where to send it

- **Slack and many other chats** give you an address for incoming messages, a *webhook*. They expect JSON, for Slack
  `{"text": "…"}`: [send it with `jq` and `curl`](/howto/send-json-with-curl/).
- **ntfy** takes plain text, as in the example, and shows it on your phone. [What to know about it](/howto/tell-me-when-it-is-done/#on-your-phone).
- **Mail**: `mail -s "backup failed" ada@example.com < backup.log` works if the server is set up to send mail.
  Many aren't, so try it first.

Everybody who knows such an address can write to it. Treat it
[like a password](/howto/keep-passwords-out-of-scripts/).

## Say what went wrong

The last lines of the log save you logging in to look. Send them with the message:

```sh
curl -fsS -m 10 -o /dev/null "$alert_url" \
  --data-raw "backup.sh failed: $(tail -n 5 "$logfile")" || true
```

`--data-raw` sends the text as it is, even if it begins with `@`, which `-d` would take for the name of a file.

## With cron alone

cron mails you everything a job prints, if the server can send mail. So a script that's silent when all goes
well, and prints only errors, needs no code for this. Put `MAILTO=ada@example.com` above the jobs in the crontab.

## When it doesn't run at all

A script can't report that the server was off, or that somebody deleted the crontab. No message then looks like
success. Turn it round: let the script report each **success**, to a service that raises the alarm when the
report is missing. Healthchecks and Uptime Kuma do that. It's one line at the end of the script:

```sh
curl -fsS -m 10 --retry 3 -o /dev/null https://hc-ping.com/your-id || true
```

More about it, with a script that looks at the disk, the services and the backups: [Watch over a server](/guides/monitor-a-server/#who-watches-the-watcher).

## Usual mistakes

- **Never tried.** Make the script fail once on purpose, and see whether the message arrives.
- **`trap … ERR` alone** doesn't notice an `exit 1` of your own. `EXIT` covers both.
- **A second `trap … EXIT`** replaces the first. If you also delete temporary files, do both in one function,
  and save `$?` in its first line.
- **A message each time, also when all is well.** After a week nobody reads them.
