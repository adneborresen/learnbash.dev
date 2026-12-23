---
title: How do I see when a certificate expires?
description: "Show the expiry date of a website's TLS certificate or of a certificate file with openssl, and check a list of servers with a script."
category: Network
keywords: [ssl certificate expiry date, check certificate expiration, tls certificate, openssl enddate, checkend, certificate has expired, days until certificate expires, https certificate check, let's encrypt renew]
related: [commands/openssl, guides/host-a-website, errors/ssl-certificate-problem, howto/is-the-website-up, guides/cron, howto/send-a-message-when-it-fails, guides/monitor-a-server]
exercises: []
---

```sh
echo | openssl s_client -connect shop.example.com:443 2> /dev/null |
  openssl x509 -noout -enddate
```

```
notAfter=Apr 12 08:14:30 2026 GMT
```

After that moment, browsers show a warning and `curl` refuses. The first `openssl` connects and receives the certificate,
the second one reads the date in it. `echo |` ends the connection, which would otherwise wait for you to type.
(`openssl` is on nearly every server, but not on this practice machine.)

Without `openssl`, ask `curl`. `-k` lets it go on even if the certificate has expired already. Use that only for looking:

```sh
curl -skv -o /dev/null https://shop.example.com 2>&1 | grep 'expire date'
```

## In a script: is there enough time left?

`-checkend` takes a number of seconds and answers with the exit status. This is for two weeks:

```sh
if ! echo | openssl s_client -connect shop.example.com:443 2> /dev/null |
    openssl x509 -noout -checkend $(( 14 * 24 * 3600 )) > /dev/null; then
  echo "shop.example.com: less than 14 days left, or no answer" >&2
fi
```

Certificates from Let's Encrypt are valid for 90 days, and a program renews them when about a third of the time is left.
So if fewer than 14 days remain, the renewal has been failing for a while. Let's Encrypt has announced shorter times: 64
days from February 2027 on, and 45 from February 2028 on. For those of 45 days, take 10 instead of 14.

## A whole list of servers

Write the names into a file, one per line. A port other than 443 follows after a space:

```
shop.example.com
mail.example.com 993
old.example.com
```

This script, `certificates.sh`, turns each date into the number of days that are left, and puts the most urgent first:

```sh
#!/bin/bash
while read -r name port; do
  end=$(timeout 10 openssl s_client -connect "$name:${port:-443}" \
    < /dev/null 2> /dev/null | openssl x509 -noout -enddate 2> /dev/null)
  if [[ -z $end ]]; then
    echo "0 $name: no certificate received"
    continue
  fi
  seconds=$(( $(date -d "${end#*=}" +%s) - $(date +%s) ))
  echo "$(( seconds / 86400 )) $name"
done < servers.txt | sort -n
```

```
0 old.example.com: no certificate received
8 mail.example.com
61 shop.example.com
```

`< /dev/null` is important: without it, `openssl` would read the rest of the list. `${end#*=}` cuts off `notAfter=`, and
`timeout` gives up on a server that doesn't answer. A date in the past gives a negative number.
On a Mac, use `gdate` from the Homebrew package `coreutils` instead of `date`.

Let [cron](/guides/cron/) run it every morning, and keep only what's urgent: `bash certificates.sh | awk '$1 < 14'`. As
long as all is well, that prints nothing. How the lines reach you is on the page about
[messages from a script](/howto/send-a-message-when-it-fails/).

## A certificate in a file

```sh
sudo openssl x509 -noout -enddate -in /etc/letsencrypt/live/shop.example.com/cert.pem
```

Only root may look into this folder, so it needs `sudo`. For a file of your own, it doesn't.

If the file has a new date and the website still shows the old one, the web server hasn't read the file again:
`sudo systemctl reload nginx`.

## Usual mistakes

- **`Could not find certificate from <stdin>`**, in older versions `Could not read certificate` or `unable to load
  certificate`: nothing came. Take away `2> /dev/null` to see why. Maybe the name or the port is wrong.
- **The wrong certificate.** A server with several websites chooses by name. If you connect to an IP address, say which
  site you mean: `-connect 203.0.113.10:443 -servername shop.example.com`.
- **A mail server on port 25 or 587** begins without encryption. Add `-starttls smtp`.
- **The date is fine, but the browser still complains.** Then something else is wrong, such as the name or the chain:
  see [`SSL certificate problem`](/errors/ssl-certificate-problem/).
