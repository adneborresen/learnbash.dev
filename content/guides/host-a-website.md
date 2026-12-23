---
title: Put a website on your own server
description: "From an empty Ubuntu server to a site with https: the domain, nginx, a server block, copying the files with rsync, certbot, and what to do with 403, 404 and 502."
category: Work on servers
keywords: [host website, nginx tutorial, nginx server block, sites-available, sites-enabled, certbot nginx, let's encrypt, point domain to server, welcome to nginx, conflicting server name, nginx reverse proxy, nginx 403 forbidden]
related: [guides/first-hour-on-a-server, guides/website-is-down, commands/rsync, howto/when-does-a-certificate-expire, commands/ufw]
exercises: [go-live, an-exact-copy, site-says-forbidden, did-it-answer]
setup: |
  mkdir -p site/images site/.git
  echo '<h1>Shop</h1>' > site/index.html
  echo 'h1 { color: navy }' > site/main.css
  echo 'logo' > site/images/logo.svg
  echo 'ref: refs/heads/main' > site/.git/HEAD
  chmod 700 site/images
  chmod 600 site/main.css
  touch -d '2026-12-01 09:00' site/index.html site/main.css site/images/logo.svg site/images site
---

You need three things: a folder with finished pages (HTML, CSS, pictures), a domain, and a server with Ubuntu or
Debian that you can log in to with SSH. If the server is new, spend [the first hour](/guides/first-hour-on-a-server/)
on it before anybody else can reach it.

The example is `shop.example.com` on the server `web01`. This practice machine has no nginx. The output comes from an
Ubuntu server, unless there's a Run button. Only the addresses in step 1 are invented.

## 1. Point the name to the server

Your provider's control panel shows the addresses of the server, and so does `ip -brief address` on the server itself. (If that
one begins with `10.`, `172.16.` to `172.31.` or `192.168.`, it's only for the provider's own network. Take the one from the
control panel.) Then create the records where you bought the domain, usually on a page called "DNS":

| Type | Name | Value |
|---|---|---|
| `A` | `shop` | `203.0.113.10`, the IPv4 address |
| `AAAA` | `shop` | `2001:db8::10`, the IPv6 address |

For `example.com` itself, the name is `@`. If your server has no IPv6 address, leave out `AAAA`, and delete an old one:
a record that leads elsewhere means that some visitors don't get through, and perhaps no certificate either.

From your own computer, see whether it has arrived:

```sh
dig +short shop.example.com A
dig +short shop.example.com AAAA
```

```
203.0.113.10
2001:db8::10
```

A new name is often there after some minutes. A changed one can take hours, until others have forgotten the old
address. You can go on in the meantime. Only step 5 needs the name.

## 2. Install nginx, open the firewall

```sh
sudo apt update
sudo apt install nginx
sudo ufw allow 'Nginx Full'
```

nginx runs at once, and starts with the machine. `Nginx Full` stands for the ports 80 (http) and 443 (https). If your
provider has a firewall in its control panel, open both there as well. `http://` and the name or the address of the
server now show a page with the title "Welcome to nginx!".

A fresh Debian has no `ufw`. Leave out the third line there, or [set it up first](/commands/ufw/).

## 3. A folder for the site

```sh
sudo mkdir -p /var/www/shop.example.com
sudo chown ada: /var/www/shop.example.com
```

The folder belongs to you, so that you can copy files without `sudo`. nginx runs as the user `www-data` and only needs to
**read** them. That's what the usual permissions allow: 755 for folders, 644 for files. Never 777: then every program on the
machine may change your site.

Your home folder is the wrong place. On Ubuntu, other users can't look into it, and `www-data` is one of them.

Now copy the files, from **your own computer**. First only look, with `-n`:

```sh
rsync -avn --delete --exclude=.git --chmod=D755,F644 site/ ada@shop.example.com:/var/www/shop.example.com/
```

If the list is right, run it without the `n`. As long as the name doesn't lead to the server yet, write the address
instead: `ada@203.0.113.10:/var/www/…`.

The slash after `site` is important: without it, you get a folder `site` in the folder. `--delete` removes what you've
deleted at home. `--exclude` leaves out what isn't for visitors, such as `.git` or a file with passwords.

`--chmod` sets the permissions of the copy. Without it, `rsync -a` takes them along from home, and visitors get "403
Forbidden" for a file that's private there. You can try it here, with a folder instead of a server:

```run
rsync -a --delete --exclude=.git --chmod=D755,F644 site/ www/
ls -l site www
```

```output
site:
total 8
drwx------ 2 learner learner 60 Dec  1 09:00 images
-rw-r--r-- 1 learner learner 14 Dec  1 09:00 index.html
-rw------- 1 learner learner 19 Dec  1 09:00 main.css

www:
total 8
drwxr-xr-x 2 learner learner 60 Dec  1 09:00 images
-rw-r--r-- 1 learner learner 14 Dec  1 09:00 index.html
-rw-r--r-- 1 learner learner 19 Dec  1 09:00 main.css
```

For a new version of the site, repeat the same `rsync`. nginx doesn't have to be restarted for it.

## 4. Tell nginx about it

Each site gets a file of its own. Write `/etc/nginx/sites-available/shop.example.com`:

```nginx
server {
    listen 80;
    listen [::]:80;
    server_name shop.example.com;

    root /var/www/shop.example.com;
    index index.html;

    location / {
        try_files $uri $uri/ =404;
    }
}
```

| Line | Meaning |
|---|---|
| `listen` | The port, once for IPv4 and once for IPv6 |
| `server_name` | The name in the browser's address bar. It decides which site is shown. Several names go on the same line |
| `root` | The folder with the files |
| `index` | What to show when only a folder is asked for |
| `try_files` | Look for a file with this name, then for a folder, otherwise answer 404 |

Only what is in `sites-enabled` counts, so put a link there. Then check, and load it:

```sh
sudo ln -s /etc/nginx/sites-available/shop.example.com /etc/nginx/sites-enabled/
sudo nginx -t
sudo systemctl reload nginx
```

```
nginx: the configuration file /etc/nginx/nginx.conf syntax is ok
nginx: configuration file /etc/nginx/nginx.conf test is successful
```

`nginx -t` names the file and the line if there's a mistake. Even then, `reload` breaks nothing: nginx goes on with the
old settings.

You can test the site on the server before the name leads there:

```sh
curl -H 'Host: shop.example.com' http://localhost/
```

```
<h1>Shop</h1>
```

## 5. https

Let's Encrypt gives out certificates for free, and `certbot` fetches one and enters it into your file:

```sh
sudo apt install certbot python3-certbot-nginx
sudo certbot --nginx -d shop.example.com
```

The first time it asks three questions:

- your e-mail address. (Newer versions let you skip it. Let's Encrypt doesn't use it to warn you before a certificate expires.)
- whether you accept the terms. `y`
- whether a foundation may send you news. `n` is fine.

```
Requesting a certificate for shop.example.com

Successfully received certificate.
Certificate is saved at: /etc/letsencrypt/live/shop.example.com/fullchain.pem
Key is saved at:         /etc/letsencrypt/live/shop.example.com/privkey.pem
This certificate expires on 2027-03-23.
…
Successfully deployed certificate for shop.example.com to /etc/nginx/sites-enabled/shop.example.com
Congratulations! You have successfully enabled HTTPS on https://shop.example.com
```

(Our server can't be reached from outside, so a test program played the part of Let's Encrypt here.)

To prove that the name is yours, Let's Encrypt fetches a file from your server, on **port 80**. So the name has to lead
there, and the port has to be open to the whole world, now and at each renewal. If you see `Certbot failed to
authenticate some domains`, one of the two isn't true. The line `Detail:` says what it got. After five failures within an
hour, Let's Encrypt makes you wait. This is a rehearsal that doesn't count:

```sh
sudo certbot certonly --nginx --dry-run -d shop.example.com
```

Look at your file afterwards. It now has lines for port 443, marked `# managed by Certbot`, and a second block that sends visitors
from `http` to `https`:

```sh
curl -sI http://shop.example.com/
```

```
HTTP/1.1 301 Moved Permanently
…
Location: https://shop.example.com/
```

The certificate renews itself. A [timer](/guides/systemd-timers/) looks twice a day whether it's time. See that it's there, and that
a renewal would work:

```sh
systemctl list-timers certbot
sudo certbot renew --dry-run
```

```
Congratulations, all simulated renewals succeeded:
  /etc/letsencrypt/live/shop.example.com/fullchain.pem (success)
```

Nobody writes to you if that stops working one day. [Check the date yourself](/howto/when-does-a-certificate-expire/), with a script.

## It shows something else

nginx writes down every request, and the reason for most errors. Open both files, then load the page again:

```sh
sudo tail -f /var/log/nginx/access.log /var/log/nginx/error.log
```

| You see | Cause |
|---|---|
| "Welcome to nginx!" | No `server_name` fits. The link in `sites-enabled` is missing, the name is misspelt, or nginx wasn't reloaded |
| Another site of yours | The same. Without a match, nginx takes the default site, or else the first file. With `https`, it also happens to a site that has no certificate yet |
| 403, and in the log `directory index of … is forbidden` | There's no `index.html` in the folder. Often everything is one folder too deep |
| 403 or 404, and in the log `(13: Permission denied)` | nginx may not read the file, or not go into one of the folders above it |
| 404 | There's no such file in `root`. Upper and lower case are different on Linux |
| 502 | [The program behind nginx](#a-program-behind-nginx) doesn't answer |
| Nothing, until the browser gives up | A firewall. [From the outside in](/guides/website-is-down/) |

`namei -l` shows the permissions of every folder on the way. nginx needs an `x` for others on each folder, and an `r` on the
file:

```run
namei -l ~/site/images/logo.svg
```

```output
f: /home/learner/site/images/logo.svg
drwxr-xr-x root    root    /
drwxr-xr-x root    root    home
drwxr-xr-x learner learner learner
drwxr-xr-x learner learner site
drwx------ learner learner images
-rw-r--r-- learner learner logo.svg
```

Here it's the folder `images` that keeps everybody else out.

This warning comes from `nginx -t`, which still says that the test is successful:

```
[warn] conflicting server name "shop.example.com" on 0.0.0.0:80, ignored
```

Two files have the same `server_name`, and nginx uses only the first. Find them with
`grep server_name /etc/nginx/sites-enabled/*`. (`grep -r` passes over links, and finds
nothing there.) Often one is a backup copy: nginx reads **every** file in that folder, whatever it's called.

## A second site

One server can hold many, all with the same address. Repeat steps 1 and 3 to 5 with the new name: a record, a folder, a file, a
link, a certificate.

To take one away, remove its link first and reload nginx. Only then delete the certificate, because nginx doesn't
start if a file is missing that its settings name:

```sh
sudo rm /etc/nginx/sites-enabled/blog.example.com
sudo nginx -t && sudo systemctl reload nginx
sudo certbot delete --cert-name blog.example.com
```

## A program behind nginx

Perhaps your site isn't a folder with files but a program, in Node or Python for example, that listens on a port of its own.
Leave the port closed to the outside, and let nginx pass the requests on. In the server block, this replaces `root`, `index` and
the old `location`:

```nginx
    location / {
        proxy_pass http://127.0.0.1:3000;
        include proxy_params;
    }
```

`proxy_params` is a file with four lines that comes with nginx on Debian and Ubuntu. They tell the program what it can't see any
more: the name that the visitor asked for (`Host`), the visitor's address (`X-Real-IP`, `X-Forwarded-For`), and
whether it was `http` or `https` (`X-Forwarded-Proto`). Without them, all visitors seem to come from `127.0.0.1`.

"502 Bad Gateway" means that nginx got no proper answer from the program. `error.log` says why:

```
connect() failed (111: Connection refused) while connecting to upstream, … upstream: "http://127.0.0.1:3000/"
```

Nothing listens on that port. Look with `sudo ss -ltnp`. Is the program running, and is it the same port? Let
[systemd start it](/guides/run-a-script-as-a-service/), so that it comes back after a crash and after a restart.

If uploads fail with 413, nginx refuses everything above 1 MB. Add `client_max_body_size 20m;` to the server block.

## Usual mistakes

- **`Job for nginx.service failed`** after `reload`. There's a mistake in the settings. The site goes on with the old ones, until the
  next restart: then nginx doesn't start. `sudo nginx -t` names the file and the line.
- **Edited, but nothing changes.** Is the file in `sites-enabled` really a link, or a copy? `ls -l` shows it. And the browser
  keeps old pages: `curl` doesn't.
- **`failed (2: No such file or directory)` for a file in `sites-enabled`.** The link leads nowhere. Use the full path
  with `ln -s`.
- **nginx doesn't start, `Address already in use`.** [Another web server](/errors/address-already-in-use/) has the port, mostly
  Apache.
- **A site that is there twice**, with `www` and without. Create a record for each, put both into `server_name`, and give both to
  certbot: `-d shop.example.com -d www.shop.example.com`.
- **On Fedora and Red Hat** there are no `sites-available` and `sites-enabled`. The file goes into `/etc/nginx/conf.d/`, and its name
  has to end in `.conf`. nginx has to be switched on: `sudo systemctl enable --now nginx`. [SELinux](/guides/selinux/) may refuse
  what the permissions allow.
