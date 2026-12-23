---
title: "The website is down: what to check"
description: "A checklist from the outside in: name, connection, web server, application, certificate. What each error means and where to look next."
category: Work on servers
keywords: [site not reachable, 502 bad gateway, 503 service unavailable, connection refused, nginx not starting, troubleshoot website, curl status code, dns not resolving, certificate expired, apache not starting, "curl: (52) Empty reply from server", "curl: (56) Recv failure: Connection reset by peer"]
related: [commands/curl, commands/ss, commands/systemctl, errors/connection-refused, guides/host-a-website, guides/read-logs]
exercises: [did-it-answer, is-anybody-listening, ask-the-server, is-the-site-up, site-says-forbidden, wrong-host]
setup: |
  mkdir -p www/cgi-bin
  printf '<h1>Shop</h1>\n' > www/index.html
  cat > www/cgi-bin/cart <<'EOF'
  #!/bin/sh
  printf 'Status: 503 Service Unavailable\r\nContent-Type: text/plain\r\n\r\n'
  echo "database not reachable"
  EOF
  chmod +x www/cgi-bin/cart
  start_web_server "$LEARNER_HOME/www" 8080
  host_names shop.test
---

Between a visitor and a page there are several steps: the name, the network, the web server, the
application, the database. Go through them from the outside. The first one that fails is where you
work.

The examples use a shop that runs on this machine at `http://shop.test:8080`.

## 1. See it yourself

Somebody says the site is down. Ask for the exact address and the message, then look from a command
line. A browser may show you an old copy:

```run
curl -sS -o /dev/null -w '%{http_code}\n' http://shop.test:8080/
curl -sS -o /dev/null -w '%{http_code}\n' http://shop.test:8080/cgi-bin/cart
```

```output
200
503
```

The front page works and the cart doesn't. That's a different problem from "nothing works", and it
took ten seconds to find out.

What you get tells you where to go on:

| `curl` says | It means | Go to |
|---|---|---|
| `Could not resolve host` | The name isn't known | 2 |
| `Connection timed out` | The machine or a firewall doesn't answer | 3 |
| `Connection refused`, `Couldn't connect to server` | The machine is there, but nothing listens on the port | 4 |
| `Empty reply from server`, `Recv failure: Connection reset by peer` | Something is there and hung up without an answer | [below](#somebody-hangs-up) |
| `SSL certificate problem` | Certificate expired or wrong | 6 |
| 502, 503, 504 | The web server runs, the application behind it doesn't | 5 |
| 500 | The application runs and has an error | 5 |
| 403, 404 | Wrong path, or missing permissions | 5 |
| 301, 302 | It sends visitors to another address, such as `https://` | Ask again with `curl -L`, which goes there |
| 200 | It works. For you | 8 |

## 2. The name

```run
curl -sS http://shopp.test:8080/
getent hosts shop.test
```

```output
curl: (6) Could not resolve host: shopp.test
127.0.0.1         shop.test  shop.test
```

First check the spelling. `getent hosts` asks the way programs do, including `/etc/hosts`. `dig`
asks the name servers directly:

```sh
dig +short shop.example.com
dig +short shop.example.com @1.1.1.1
```

Is it the address of your server? If there's no answer at all: has the domain been paid for
(`whois example.com`, from the package `whois`)? Was a record changed lately? A change takes as long to arrive as
the TTL of the old record says.

## 3. The way there

Can you log in with SSH? Then the machine is up and the network works; go to 4. If not:

```sh
ping -c 3 shop.example.com
nc -zv shop.example.com 443
```

`ping` may be blocked, so no answer proves little. `nc -z` tries the port itself. If nothing gets
through, look into the control panel of your provider: is the machine running, is there a known
fault, does its firewall allow ports 80 and 443? Most providers also offer a console that works
without the network.

## 4. Is the web server running?

On the server:

```sh
systemctl status nginx
sudo ss -ltnp
```

`ss` lists the ports that somebody listens on. This is what it looks like for the shop:

```run
ss -ltn 'sport = :8080'
```

```output
State … Local Address:Port …
LISTEN … 127.0.0.1:8080 …
```

`127.0.0.1` means that only this machine can connect, which is right for an application behind
nginx. The web server itself must show `0.0.0.0:443` or `[::]:443`.

If it isn't running, find out why before you start it:

```sh
sudo nginx -t                               # is the configuration valid?
sudo journalctl -u nginx -n 50 --no-pager   # what did it say at the end?
sudo systemctl start nginx
```

For Apache it's `apachectl configtest`. `Address already in use` means that another program has the
port; `sudo ss -ltnp` names it.

## 5. The application

The web server answers, but with an error. Its error log says what it was waiting for:

```sh
sudo tail -n 50 /var/log/nginx/error.log
```

`connect() failed (111: Connection refused) while connecting to upstream` means that the application
behind nginx isn't running. `upstream timed out` means that it is, and takes too long.

Ask the application directly, past the web server:

```run
curl -sS http://localhost:8080/cgi-bin/cart
```

```output
database not reachable
```

Often the answer is this plain. If not, the log of the application at the time of the error has it:
`sudo journalctl -u shop --since '10 min ago'`. Look for the [first error](/guides/read-logs/), not the
last.

Then go one step further. Does the [database](/guides/databases-from-the-shell/#when-it-doesnt-work) run? `systemctl status mariadb`. For PostgreSQL on Debian and
Ubuntu, that always says `active (exited)`; there, `pg_lsclusters` shows whether it's `online` or
`down`. Can the application reach it?

```run
nc -zv localhost 5432 || echo "nothing listens on port 5432"
```

```output
nothing listens on port 5432
```

Two causes hide behind many different messages, so check them early:

```sh
df -h      # a full disk
free -h    # no memory left
```

See [disk full](/guides/disk-full/) and [server is slow](/guides/server-is-slow/).

A 403 or 404 for a file that exists: does the web server look in the right folder
(`sudo nginx -T | grep root`), and may it [read](/guides/permissions/) it, every folder on the way
included?

### Somebody hangs up

`curl: (52) Empty reply from server` and `curl: (56) Recv failure: Connection reset by peer` mean: the connection was made and then closed, with no answer.
The usual reasons:

- **It's an `https` port, and you asked with `http://`.** Try `https://`, with `-k` for this one test if it's your own certificate.
- **The program crashed over your request.** Ask again and look at its log at the same moment.
- **It runs in a container and listens only on `127.0.0.1` in there.** Docker takes your connection, finds nobody inside and closes it. The program has to
  listen on `0.0.0.0`.

## 6. The certificate

```sh
echo | openssl s_client -connect shop.example.com:443 2> /dev/null |
  openssl x509 -noout -dates
```

`notAfter` is the date it ends. Certificates from Let's Encrypt are renewed automatically, so an
expired one means that the renewal has been failing for weeks. `sudo certbot renew --dry-run` tells
you why. If the new certificate is there already, the web server only has to read it:
`sudo systemctl reload nginx`.

## 7. What changed?

A site that worked yesterday doesn't break by itself. Ask, and look:

- A new version of the application? Go back to the previous one first, and look for the bug
  afterwards.
- A change in the configuration? `sudo find /etc/nginx -mtime -2 -ls` lists what was changed in the last
  two days.
- An update: `/var/log/apt/history.log`, `dnf history`
- A restart, after which something doesn't start by itself: `uptime`, `systemctl --failed`,
  `systemctl is-enabled nginx`

## 8. It works for me

Then find out what is different for the others: another network, an old address in their name
server, a proxy, a browser with an old copy, only one page, only when logged in. Test from outside,
for example with a phone that isn't in the office Wi-Fi.

## Afterwards

Check with the same command as at the beginning, not with a feeling:

```run
until curl -fsS -o /dev/null http://shop.test:8080/; do sleep 5; done
echo "it answers again"
```

```output
it answers again
```

`-f` makes `curl` fail for a 404 or 503. Without it, an error page counts as an answer.

Tell the people who wrote to you. Note what it was, and what would have shown it earlier. A small
check every five minutes, from another machine, finds the next one before your customers do:

```sh
curl -fsS -m 10 -o /dev/null https://shop.example.com/ || echo "shop is down"
```

[cron](/guides/cron/) can start it and mail you the line.
