---
title: "Failed to fetch"
description: "apt couldn't download a list or a package. The end of the line says why: 404, no network, a missing key or a clock that is wrong."
category: Running commands
keywords: ["Unable to fetch some archives", "Some index files failed to download", "404 Not Found [IP", "does not have a Release file", "signatures couldn't be verified", "is not signed", "is needed to verify signature", "signatures were invalid", "is not valid yet", "Hash Sum mismatch", "File has unexpected size", NO_PUBKEY, "GPG error"]
related: [commands/apt, errors/unable-to-locate-package, errors/could-not-resolve-host, errors/unmet-dependencies, guides/package-managers, howto/use-a-proxy]
exercises: []
---

## What it means

```
$ sudo apt install curl
E: Failed to fetch http://security.ubuntu.com/ubuntu/pool/main/c/curl/curl_8.5.0-2ubuntu10.16_amd64.deb  404  Not Found [IP: 91.189.91.81 80]
E: Unable to fetch some archives, maybe run apt-get update or try with --fix-missing?
```

`apt` wanted to download something and didn't get it. The reason is at the end of the line, after the address. (This practice
machine has no `apt` and no internet, so the examples can't be run here.) Newer versions of `apt` write `Error:` and `Warning:`
instead of `E:` and `W:`.

| At the end of the line | Cause |
|---|---|
| `404  Not Found` | The file isn't on the server: a package that was replaced, or the lists of a whole release. See below |
| `403  Forbidden` | The server or [a proxy](/howto/use-a-proxy/) on the way refuses to deliver it. In a company, ask who looks after the network |
| `Temporary failure resolving`, `Could not resolve` | No network, or the name can't be looked up: [Could not resolve host](/errors/could-not-resolve-host/) |
| `Could not connect to`, `connection timed out` | The server can't be reached: [Connection timed out](/errors/connection-timed-out/) |
| `certificate verify failed`, `The certificate is NOT trusted` | [SSL certificate problem](/errors/ssl-certificate-problem/). In a small container, the package `ca-certificates` is missing |
| `signatures couldn't be verified` | A key is missing. See below |
| `Hash Sum mismatch`, `File has unexpected size` | What arrived isn't what was announced. See below |

Read the address too. It says whose server it is: that of your Linux, or that of a program which you've added yourself.

## 404 for a package

Your list of packages is old. In the meantime the server got a newer version of `curl` and deleted the one in your list. Fetch
a new list and try again:

```sh
sudo apt update
sudo apt install curl
```

`--fix-missing` doesn't help here. It installs the rest without the package that you wanted.

In a Dockerfile, [both belong in the same `RUN` line](/errors/unable-to-locate-package/), or Docker takes an old list from its cache.

## does not have a Release file

```
$ sudo apt update
Err:2 https://download.docker.com/linux/ubuntu wilma Release
  404  Not Found [IP: 3.170.51.45 443]
E: The repository 'https://download.docker.com/linux/ubuntu wilma Release' does not have a Release file.
```

The server is there, but has nothing for a release of this name. The name is the word after the address, here `wilma`. Find the
file it's in, and compare it with the name of your release:

```sh
grep -rn wilma /etc/apt/sources.list /etc/apt/sources.list.d/
grep CODENAME /etc/os-release
```

**The name is wrong.** `wilma` is Linux Mint 22. It's built on Ubuntu 24.04, and Docker only knows Ubuntu's name for that, `noble`.
On Mint, use the name after `UBUNTU_CODENAME=`.

**The source has nothing for your release yet.** This is usual after an upgrade to a new Ubuntu. Switch the source off until it has.
`apt` ignores files with this ending:

```sh
cd /etc/apt/sources.list.d
sudo mv docker.list docker.list.disabled
```

**Your release is too old.** If the address is that of Ubuntu itself, look at the version. Those between two LTS versions, such as
24.10 or 25.04, get updates for nine months only. Some time later, their packages move to another server, and you have to
change the addresses:

```sh
sudo sed -i.bak -E \
  's#//[a-z0-9.-]*(archive|security)\.ubuntu\.com#//old-releases.ubuntu.com#' \
  /etc/apt/sources.list.d/ubuntu.sources
sudo apt update
```

Before 24.04, the addresses are in `/etc/apt/sources.list`. LTS versions such as 20.04 stay where they were, also after their five
years. For them, this change would be wrong. Debian moves its old packages to `archive.debian.org`.

This gets `apt` going again, but there are no security updates any more. Use it to upgrade the system, not to stay.

## NO_PUBKEY: the signatures couldn't be verified

```
W: GPG error: https://download.docker.com/linux/ubuntu noble InRelease: The following signatures couldn't be verified because the public key is not available: NO_PUBKEY 7EA0A9C3F273FCD8
E: The repository 'https://download.docker.com/linux/ubuntu noble InRelease' is not signed.
```

Every source signs its lists, so that nobody can change them on the way. To check the signature, `apt` needs the public key of the
source, and doesn't have it. Debian 13 says `Missing key 7EA0A9C3F273FCD8, which is needed to verify signature`.

For a source of the kind `ppa:OWNER/NAME`, `sudo add-apt-repository ppa:OWNER/NAME` fetches the key as well. For any other, the website
of the maker says where its key is. Put it into `/etc/apt/keyrings`, here for Docker:

```sh
sudo curl -fsSL https://download.docker.com/linux/ubuntu/gpg -o /etc/apt/keyrings/docker.asc
sudo chmod a+r /etc/apt/keyrings/docker.asc
```

Then name this file in the line of the source, in `/etc/apt/sources.list.d/docker.list`:

```
deb [signed-by=/etc/apt/keyrings/docker.asc] https://download.docker.com/linux/ubuntu noble stable
```

If the file ends in `.sources`, it's a line of its own: `Signed-By: /etc/apt/keyrings/docker.asc`.

The key is there, and the message stays? Check three things:

- The path after `signed-by=` is exactly that of the file.
- The ending is right. A key that begins with `-----BEGIN PGP PUBLIC KEY BLOCK-----` has to end in `.asc`, a binary one in `.gpg`.
- Everybody may read the file, because `apt` checks the signature as a user of its own, not as root. If not, Ubuntu 22.04 and 24.04
  say `Unknown error executing apt-key`.

`EXPKEYSIG` instead of `NO_PUBKEY` means that your copy of the key has expired. Download it again.

## is not valid yet

```
E: Release file for http://archive.ubuntu.com/ubuntu/dists/noble-updates/InRelease is not valid yet (invalid for another 51d 18h 58min 20s). Updates for this repository will not be applied.
```

Your clock is slow, so the list seems to come from the future. Compare `date` with another clock, then let the system set it from
the network with `sudo timedatectl set-ntp true`. If it stays wrong: [Is the clock right?](/howto/is-the-clock-right/)

In WSL, the clock can fall behind while Windows sleeps. `wsl --shutdown` in PowerShell and a new start repair that. A container uses
the clock of the machine it runs on.

`is expired (invalid since …)` is the opposite: the clock is fast, or nobody looks after this source any more.

## Hash Sum mismatch

The server is just being updated, or a proxy on the way delivered an old copy. `File has unexpected size … Mirror sync in progress?`
is the same problem. Wait a few minutes and run `sudo apt update` again. If the message stays, delete the lists. `apt` then fetches
all of them again:

```sh
sudo rm -r /var/lib/apt/lists/*
sudo apt update
```

## Usual mistakes

- **Not noticing it.** `apt update` often only warns, with `W: Some index files failed to download`, and goes on with the old lists.
  Even the exit status is 0. In a script, write `apt-get update --error-on=any`.
- **`apt-key add`**, from old instructions. Such a key is trusted for every source, not only for its own. Debian 13 and Ubuntu 26.04
  don't have the command any more.
- **`[trusted=yes]`** to get rid of the message. Then nobody checks what you install as root.
