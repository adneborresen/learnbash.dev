---
title: How do I check whether a website is up?
description: Test a website from a script with curl, look for a word on the page, and get told only when it goes down or comes back.
category: Network
keywords: [check website status, http status code, site down, uptime check, monitor url, ping website, health check, curl status code, is server reachable]
related: [commands/curl, guides/website-is-down, howto/send-a-message-when-it-fails, howto/wait-until-a-port-answers, guides/cron, guides/monitor-a-server]
exercises: [did-it-answer]
setup: |
  host_names shop.example
  mkdir -p www/cgi-bin
  printf '<h1>Shop</h1>\n<button>Add to basket</button>\n' > www/index.html
  cat > www/cgi-bin/pay <<'CGI'
  #!/bin/sh
  printf 'Status: 503 Service Unavailable\nContent-Type: text/plain\n\nback soon\n'
  CGI
  chmod 755 www/cgi-bin/pay
  start_web_server "$LEARNER_HOME/www" 80
---

```run
if curl -fsSL -m 10 -o /dev/null http://shop.example/; then
  echo "the shop is up"
else
  echo "the shop is down"
fi
```

```output
the shop is up
```

`curl` asks for the page as a browser would. `-f` makes it fail on error pages such as 404 or 503, `-L` follows
redirects, and `-m 10` gives up after ten seconds. The page itself isn't needed and goes to `/dev/null`. `-sS`
shows nothing except error messages.

(`shop.example` is a small web server on this practice machine.)

## Several addresses

```run
for url in http://shop.example/ http://shop.example/cgi-bin/pay; do
  code=$(curl -sL -m 10 -o /dev/null -w '%{http_code}' "$url") || true
  echo "$code $url"
done
```

```output
200 http://shop.example/
503 http://shop.example/cgi-bin/pay
```

`-w '%{http_code}'` prints the status code. 200 is all right, codes from 400 on are errors, and `000` means that
there was no answer at all.

## Is it the right page?

Some sites answer with 200 although nothing works. Look for a text that's only there when all is well:

```sh
page=$(curl -fsSL -m 10 https://shop.example.com/) || exit 1
if [[ $page != *"Add to basket"* ]]; then
  echo "the page looks wrong" >&2
  exit 1
fi
```

## Tell me only when something changes

A check that runs every five minutes shouldn't write every five minutes. This script remembers the last result
in a file, and prints a line only when it's different:

```run
cat > check-site.sh <<'END'
#!/bin/bash
set -euo pipefail
url=$1
state_file=$HOME/.check-site
old=up
if [[ -r $state_file ]]; then old=$(< "$state_file"); fi

if curl -fsSL -m 10 -o /dev/null "$url" 2> /dev/null; then
  new=up
else
  new=down
fi
if [[ $new != "$old" ]]; then
  echo "$url is $new"
  echo "$new" > "$state_file"
fi
END
bash check-site.sh http://shop.example/
mv www/index.html www/index.old
bash check-site.sh http://shop.example/
bash check-site.sh http://shop.example/
mv www/index.old www/index.html
bash check-site.sh http://shop.example/
```

```output
http://shop.example/ is down
http://shop.example/ is up
```

Four checks, two lines. In a crontab, it looks like this:

```
*/5 * * * * /home/ada/bin/check-site.sh https://shop.example.com/
```

For several sites, use a state file for each, or their results get mixed up.

cron sends what the script prints by mail, if the server can send mail. For a chat, see
[How do I get a message when my script fails?](/howto/send-a-message-when-it-fails/)

## Usual mistakes

- **`ping`** only shows that the machine answers. The website on it can still be down, and many healthy servers
  don't answer to `ping` at all.
- **The check runs on the web server itself.** Then it says nothing about the network, and is silent when the
  machine is off. Run it somewhere else.
- **Without `-f`**, an error page counts as success.
- **An alarm for every hiccup.** Add `--retry 2 --retry-delay 5 --retry-connrefused` to try again before you call it
  down.
- **It's down. What now?** The guide [My website is down](/guides/website-is-down/) goes through the causes one
  by one.
