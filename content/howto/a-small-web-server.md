---
title: How do I start a small web server?
description: "Serve the files of a folder in the browser with one command, with Python or BusyBox, open them on your phone, and stop it again."
category: Network
keywords: [simple http server, python http.server, SimpleHTTPServer, serve folder, local web server, localhost 8000, busybox httpd, test website locally, open on phone, share files in network]
related: [howto/what-uses-this-port, guides/host-a-website, howto/my-ip-address, commands/curl, errors/address-already-in-use, guides/networking-basics, howto/use-port-80-without-root]
exercises: [ask-the-server]
setup: |
  mkdir -p site
  echo '<h1>Opening hours: 9 to 17</h1>' > site/index.html
---

```sh
cd site
python3 -m http.server --bind 127.0.0.1 8000
```

`site` is the folder with your files. `http://localhost:8000` shows them in the browser, and the terminal shows each
request. Ctrl+C stops the server. If the folder has a file `index.html`, that's what you see, and otherwise a list of the
files. `--bind 127.0.0.1` means that only this computer can connect.

Python 3 is on nearly every Linux. On a Mac, it comes with Apple's developer tools, and on Windows it's `python` instead of
`python3`.

## Without Python

This practice machine has none. BusyBox, a collection of small programs, has a web server too. On Debian and Ubuntu it's
`busybox httpd`, here and on Alpine Linux `busybox-extras httpd`:

```run
busybox-extras httpd -f -p 127.0.0.1:8000 -h site &
sleep 1
curl http://localhost:8000/
```

```output
[1] …
<h1>Opening hours: 9 to 17</h1>
```

`-f` keeps it tied to the terminal, `-p` is the address and the port, and `-h` the folder. The `&` lets it run in the
background, so stop it with `kill`:

```run
kill %1
```

This one doesn't list the files of a folder. Without an `index.html`, it answers "404 Not Found".

## Open it on your phone

Leave out `--bind`, and everybody in the same network can connect:

```sh
hostname -I                    # your address on Linux, such as 192.168.1.20
python3 -m http.server 8000
```

On the phone, in the same Wi-Fi, open `http://192.168.1.20:8000`, with `http` and the port. If nothing comes, a firewall is
in the way, or the Wi-Fi for guests keeps its devices apart. With `ufw`, this lets your own network in:

```sh
sudo ufw allow from 192.168.1.0/24 to any port 8000 proto tcp
```

Stop the server when you're done, and take the rule back: the same line with `ufw delete allow`.

## The files are on a server

Don't open a port to the internet for that. Start it there with `--bind 127.0.0.1`, and let SSH bring the port to you.
On your own computer:

```sh
ssh -L 8000:localhost:8000 ada@web01
```

As long as you're logged in, `http://localhost:8000` on your computer shows the site.

## Never for the internet

These servers hand out **every** file in the folder, also `.env` with the passwords and `.git` with the whole history.
There's no password, no encryption and no protection against attacks. For a real site, [use nginx](/guides/host-a-website/) or Caddy. To send
somebody a file, use [`scp`](/commands/scp/).

## Usual mistakes

- **Started in the home folder.** Then everybody who can connect can also download your SSH keys. Go into the right folder
  first, or name it: `python3 -m http.server --directory site`.
- **[`Address already in use`](/errors/address-already-in-use/)**: another program has the port, perhaps an older copy of
  this one. Take another number, such as 8001.
- **`python -m SimpleHTTPServer`** is from Python 2 and doesn't exist any more.
- **You see the old version of a page.** The browser has kept it. Reload with Ctrl+Shift+R.
