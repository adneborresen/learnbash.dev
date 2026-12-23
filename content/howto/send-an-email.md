---
title: How do I send an email from a script?
description: "Send a mail from a Bash script with curl and an account, set up msmtp for mail and cron, and know why mails land in spam."
category: Network
keywords: [send mail bash, sendmail command, mail command linux, smtp from command line, mailx attachment, msmtp, curl smtp, cron MAILTO, email notification script, mail goes to spam, email with attachment]
related: [howto/send-a-message-when-it-fails, howto/keep-passwords-out-of-scripts, commands/curl, guides/cron]
exercises: []
setup: |
  host_names mail.example
  install -o nobody -m 644 /dev/null /srv/inbox.txt
  # A mail server that writes down the last mail it gets
  cat > /usr/local/bin/take-mail <<'EOF'
  #!/bin/bash
  say() { printf '%s\r\n' "$1"; }
  say '220 mail.example'
  while IFS= read -r line; do
    case ${line%$'\r'} in
      DATA)
        say '354 go on'
        while IFS= read -r line && [[ ${line%$'\r'} != . ]]; do
          printf '%s\n' "${line%$'\r'}"
        done > /srv/inbox.txt
        say '250 thank you' ;;
      QUIT) say '221 bye'; exit ;;
      *) say '250 mail.example' ;;
    esac
  done
  EOF
  chmod 755 /usr/local/bin/take-mail
  busybox-extras tcpsvd -E -u nobody 127.0.0.1 25 /usr/local/bin/take-mail \
    > /dev/null 2>&1 < /dev/null &
  printf '1001 lamp\n1002 desk\n1003 chair\n' > orders.txt
---

```sh
curl -sS --crlf -T - --netrc \
  --mail-from shop@example.com --mail-rcpt ada@example.com \
  smtps://smtp.example.com <<END
From: shop@example.com
To: ada@example.com
Subject: Backup finished
Date: $(date -R)

All files are copied.
END
```

`curl` can hand a mail to a mail server, the same way as the mail program on your computer. You need an account there. Your
provider's help page has the name of the server, often under "SMTP" or "outgoing mail". `smtps://` encrypts the
connection. If the provider names port 587, write `--ssl-reqd` and `smtp://smtp.example.com:587` instead.

The user name and the password don't belong in the script. `--netrc` reads them from the file `~/.netrc`, which only you may
read (`chmod 600 ~/.netrc`):

```
machine smtp.example.com
login shop@example.com
password the-password
```

Some providers, such as Gmail, want an *app password* here, which you create in the settings of the account.

## The mail itself

A mail is text: first the headers, then an empty line, then what you want to say. If other commands write it, put them in
`{ }` and send their output through a pipe. The server `mail.example` in this example is on this practice machine, and takes
mails without a password:

```run
cat > report.sh <<'END'
#!/bin/bash
set -euo pipefail
from=shop@example.com
to=ada@example.com
{
  echo "From: $from"
  echo "To: $to"
  echo "Subject: Orders of last night"
  echo "Date: $(date -R)"
  echo "Content-Type: text/plain; charset=utf-8"
  echo
  echo "$(wc -l < orders.txt) new orders:"
  cat orders.txt
} | curl -sS --crlf -T - --mail-from "$from" --mail-rcpt "$to" \
  smtp://mail.example
END
bash report.sh
cat /srv/inbox.txt
```

```output
From: shop@example.com
To: ada@example.com
Subject: Orders of last night
Date: …
Content-Type: text/plain; charset=utf-8

3 new orders:
1001 lamp
1002 desk
1003 chair
```

`-T -` sends what `curl` gets as its input. `--crlf` ends the lines the way mail servers expect it; some refuse the mail
without it. The mail goes to the address after `--mail-rcpt`, and the line `To:` is only what people see. For several
people, repeat `--mail-rcpt`.

## With an attachment

`curl` packs it for you. Text and files are parts of a form, and the headers come with `-H`:

```sh
curl -sS --netrc --mail-from shop@example.com --mail-rcpt ada@example.com \
  -H 'From: shop@example.com' -H 'To: ada@example.com' \
  -H 'Subject: Sales in June' -H "Date: $(date -R)" \
  -F '=The numbers are attached.;type=text/plain' \
  -F 'file=@sales.csv;encoder=base64' \
  smtps://smtp.example.com
```

## Why not just `mail`?

`echo "The disk is full" | mail -s "web01" ada@example.com` is the classic way, and it needs a mail system on the server.
Many have none today, and this practice machine doesn't either. If there is one, it often delivers directly from this
machine. Many hosting providers block port 25 for that, and other mail servers don't trust a sender they don't know: the
mail lands in spam, or nowhere. A real account avoids both.

`msmtp` lets `mail` use yours. It's a small program that takes the place of the mail system, and passes everything on. If
`ls /usr/sbin/sendmail` finds something, the server has a mail system already, such as Postfix. Installing `msmtp-mta`
removes it, so first be sure that no website sends its mails through it. On Debian and Ubuntu:

```sh
sudo apt install msmtp msmtp-mta bsd-mailx
```

Then put this into `~/.msmtprc`, with mode 600:

```
account default
host smtp.example.com
port 465
tls on
tls_starttls off
auth on
from shop@example.com
set_from_header on
user shop@example.com
password the-password
```

With port 587, leave out the line `tls_starttls off`. After that, `mail` works, and also `MAILTO=ada@example.com` in your
crontab: [cron](/guides/cron/) sends everything that a job prints. It gives `root` as the sender, which many providers
refuse. `set_from_header on` puts your address there. For the jobs of root, the file is `/root/.msmtprc`.

If it's only a warning for yourself, a message to a chat is easier to set up. It's one line with `curl`:
[a message when the script fails](/howto/send-a-message-when-it-fails/).

## Usual mistakes

- **No error, and no mail either.** A mail system such as Postfix takes the mail first and delivers it later, so `mail`
  can't tell you about problems. Look into the spam folder, and into the log, often `/var/log/mail.log`. `msmtp` keeps a
  log if its settings have the line `logfile ~/.msmtp.log`.
- **`curl: (67) Login denied`**: a wrong password, or the provider wants an app password.
- **Another sender than your account.** Most providers refuse it, or change it back.
- **Letters such as é or ü in the subject** arrive broken with some servers. Encode them:
  `echo "Subject: =?UTF-8?B?$(printf %s "$subject" | base64 -w 0)?="`.
