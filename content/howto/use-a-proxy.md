---
title: How do I use a proxy in the terminal?
description: "Set http_proxy, https_proxy and no_proxy for curl, wget, git and pip, tell sudo, apt and Docker about the proxy, and add the company's certificate."
category: Network
keywords: [http_proxy, https_proxy, no_proxy, proxy linux command line, apt proxy, git proxy, curl proxy, docker proxy, "407 Proxy Authentication Required", corporate proxy, unset proxy, socks proxy ssh]
related: [syntax/environment-variables, howto/set-a-variable-for-good, errors/ssl-certificate-problem, errors/could-not-resolve-host, commands/curl, howto/url-encode, commands/ssh, howto/keep-passwords-out-of-scripts]
exercises: []
setup: |
  allow_sudo
---

```sh
export http_proxy=http://proxy.example.com:8080
export https_proxy=http://proxy.example.com:8080
export no_proxy=localhost,127.0.0.1,.example.com
curl -I https://www.gnu.org
```

In many companies, programs reach the internet only through another machine, the proxy. Its address and port are in the network settings of
your browser, or the people who look after the network know them. The three lines count in this terminal, until you close it.

- `https_proxy` is for addresses with `https`. Its value still begins with `http://`: that's how your computer speaks to the proxy itself.
- `no_proxy` lists what is reached directly, such as this computer and the servers of the company.

For one command only, write it in front: `https_proxy=http://proxy.example.com:8080 wget https://…`

We ran the examples on Ubuntu 24.04 and 26.04, in a network whose only way out was a proxy (tinyproxy, and squid for the password). Blocks
with a Run button run here.

## Small letters or capitals?

**Take small letters.** Some programs also read the variables in capitals, but not all:

| Program | `http_proxy`, `https_proxy` | `HTTP_PROXY` | `HTTPS_PROXY` |
|---|---|---|---|
| `curl`, `git` | yes | no | yes |
| `wget`, `apt` | yes | no | no |
| Python, `pip` | yes | yes | yes |

Some programs, for example in Java, read none of them and have a setting of their own.

In `no_proxy`, `.example.com` stands for all names that end like that. `*.example.com` stands for nothing. A network such as `10.0.0.0/8`
counts only for addresses in numbers (`http://10.0.0.5`), and only for `curl` and `git`, not for `wget` and Python.

## For good

Add the three `export` lines to your `~/.bashrc`. For all users of the machine, write them into `/etc/environment`, there without the word
`export`. That counts from the next login. Services that `systemd` starts don't read this file. They need lines with `Environment=` in
[their unit file](/guides/run-a-script-as-a-service/).

## sudo forgets it

`sudo` starts programs without most of your variables:

```run
export https_proxy=http://proxy.example.com:8080
sudo env | grep proxy || echo "nothing"
sudo --preserve-env=https_proxy env | grep proxy
```

```output
nothing
https_proxy=http://proxy.example.com:8080
```

`sudo -E` passes on all variables, but Ubuntu 26.04 ignores it. To allow it for good, type `sudo visudo -f /etc/sudoers.d/proxy` and write
this line: `Defaults env_keep += "http_proxy https_proxy no_proxy"`. (On Ubuntu, what is in `/etc/environment` reaches `sudo` anyway.)

## apt, git and Docker

**`apt`** has its own setting, which works however you start it. Write it into `/etc/apt/apt.conf.d/95proxy`:

```
Acquire::http::Proxy "http://proxy.example.com:8080";
Acquire::https::Proxy "http://proxy.example.com:8080";
```

**`git`** reads the variables. If only `git` should use the proxy: `git config --global http.proxy http://proxy.example.com:8080`. For
addresses such as `git@github.com:…`, it uses SSH, which ignores all of this. Take the address with `https://`.

**`curl` alone**: the line `proxy = http://proxy.example.com:8080` in `~/.curlrc`.

**Docker** needs it in two files. The service that downloads the images reads `/etc/docker/daemon.json` (the first line). It has to be
restarted afterwards, and **that stops the running containers**. New containers and `docker build` get their variables from your own
`~/.docker/config.json` (the second line). With `sudo docker`, that's `/root/.docker/config.json`:

```json
{ "proxies": { "http-proxy": "http://proxy.example.com:8080", "https-proxy": "http://proxy.example.com:8080" } }
{ "proxies": { "default": { "httpProxy": "http://proxy.example.com:8080", "httpsProxy": "http://proxy.example.com:8080" } } }
```

(We tried the second one. For the first, we only let Docker check that the file is right.) If a file already has something in it, add
`"proxies"` to that, and don't replace it.

## The proxy wants a password

```
curl: (56) CONNECT tunnel failed, response 407
```

407 means "Proxy Authentication Required". Name and password go into the address: `http://ada:tea%40home@proxy.example.com:8080`. The
password here is `tea@home`. Characters such as `@`, `:`, `/`, `#` and `%` have to be [encoded](/howto/url-encode/). Otherwise `curl` says
`Unsupported proxy syntax`, and `wget` looks for a machine called `home@proxy.example.com`.

Every program that you start can read this variable, and so can root. With `curl -x http://ada:…`, it's worse: the password is in the list
of processes, where all users of the machine see it. Don't put it into a file that others may read, such as `/etc/environment`. In your
`~/.bashrc`, it's safe from other users after `chmod 600 ~/.bashrc`.

## "self-signed certificate in certificate chain"

Some companies open encrypted connections on the way and look inside. Then you get a certificate that the company has signed itself, and
`curl` doesn't trust it. Ask for the certificate of the company (a file that begins with `-----BEGIN CERTIFICATE-----`) and add it:

```sh
sudo cp office-ca.crt /usr/local/share/ca-certificates/
sudo update-ca-certificates
```

The answer must contain `1 added`. The name has to end in `.crt`. Other systems, and programs with a list of their own such as Node, are on
the page about [this message](/errors/ssl-certificate-problem/#the-authority-is-your-own). Don't switch the check off with `-k`: it's the
only protection against somebody else in between.

## A proxy of your own, through SSH

If you can log in to a server, it can pass everything on:

```sh
ssh -f -N -D 1080 ada@web01.example.com
curl -x socks5h://localhost:1080 https://www.gnu.org
```

`-D 1080` makes a SOCKS proxy on your own computer. With `socks5h`, the server looks up the names as well, with `socks5` your computer does.
A browser has a field for it in its network settings. `wget` can't use it: `Unsupported scheme`. `pkill -f 'ssh.*-D 1080'` ends it. At work,
ask first: it goes past the rules of the company's proxy.

## Is it used? Switch it off again

```sh
curl -v https://www.gnu.org 2>&1 | grep -i proxy
```

```
* Uses proxy env variable no_proxy == 'localhost,127.0.0.1,.example.com'
* Uses proxy env variable https_proxy == 'http://proxy.example.com:8080'
…
* Establish HTTP proxy tunnel to www.gnu.org:443
…
```

`env | grep -i proxy` shows what is set, and `unset` removes it, in this terminal:

```run
unset http_proxy https_proxy no_proxy HTTP_PROXY HTTPS_PROXY NO_PROXY
env | grep -i proxy || echo "no proxy"
```

```output
no proxy
```

If it comes back in the next terminal, it's in one of the files above. For one command, `curl --noproxy '*'` goes past it.

## Usual mistakes

- **A typing mistake in the address.** The message then names the proxy, and not the website:

```run
https_proxy=http://proxi.example.com:8080 curl -sS https://www.gnu.org
```

```output
curl: (6) Could not resolve proxy: proxi.example.com
```

- **`Could not resolve host`** for every address: nobody told this program about the proxy. In such a network, your computer often can't look
  up names of the internet at all.
- **`https://` in front of the proxy's own address.** `curl` then says `wrong version number`, or waits and nothing comes. Write `http://`.
- **At home, nothing works any more.** The variables are still set, and the company's proxy isn't there.
- **A server on your own computer isn't reached.** `localhost` is missing in `no_proxy`, so the proxy gets the request.
- **It works in the terminal, but not with cron.** cron doesn't read `.bashrc`. Put the lines at the top of the script.
