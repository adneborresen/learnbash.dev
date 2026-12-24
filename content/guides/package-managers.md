---
title: "Install software: apt, dnf, apk, pacman and brew"
description: "Search, install, update and remove programs on Linux and on a Mac: the same task in five package managers, and what to do if there's no package."
category: Work on servers
keywords: [install program linux, package manager, uninstall program linux, apt vs dnf, yum, homebrew, install deb file, which package provides command, update linux, curl pipe bash, snap, flatpak]
related: [commands/apt, commands/dnf, commands/apk, guides/first-hour-on-a-server, errors/unable-to-locate-package, howto/newer-version-of-a-program]
exercises: [is-it-intact]
setup: |
  mkdir -p /srv/www
  cat > /srv/www/install.sh <<'EOF'
  #!/bin/sh
  # Installs shelfctl for the current user.
  set -eu
  mkdir -p "$HOME/bin"
  curl -fsS -o "$HOME/bin/shelfctl" http://shelfctl.test/shelfctl
  chmod +x "$HOME/bin/shelfctl"
  echo 'export PATH="$HOME/bin:$PATH"' >> "$HOME/.bashrc"
  echo "shelfctl is installed"
  EOF
  printf '#!/bin/sh\necho "shelfctl 1.4"\n' > /srv/www/shelfctl
  (cd /srv/www && sha256sum shelfctl > shelfctl.sha256)
  start_web_server /srv/www 80
  host_names shelfctl.test
---

On Linux you rarely download a program from a website. You ask the *package manager* for it. It
fetches the program, everything it needs, and later the updates. Each family of systems has its own:

| System | Package manager |
|---|---|
| Debian, Ubuntu, Linux Mint, Raspberry Pi OS | `apt` |
| Fedora, Red Hat, Rocky, Alma | `dnf` (`yum` on old versions, with the same words) |
| Alpine, and many containers | `apk` |
| Arch, Manjaro | `pacman` |
| macOS | `brew`, after you've installed [Homebrew](https://brew.sh) |

If you don't know [which Linux](/howto/which-linux-is-this/) a machine has, ask it:

```run
grep -E '^(ID|ID_LIKE)=' /etc/os-release
```

```output
ID=alpine
```

Ubuntu answers `ID=ubuntu` and `ID_LIKE=debian`: if you don't know the first, the second helps. This practice
machine is an Alpine without `apk` and without internet, so you can't install anything here.

## The same task in each

The example is `tree`, a small program that draws folders. On Linux, everything that changes the
system needs `sudo` in front. `brew` must run **without** `sudo`.

| To | `apt` | `dnf` | `apk` | `pacman` | `brew` |
|---|---|---|---|---|---|
| Update the lists | `apt update` | by itself | `apk update` | together with the upgrade | `brew update` |
| Search | `apt search tree` | `dnf search tree` | `apk search tree` | `pacman -Ss tree` | `brew search tree` |
| Install | `apt install tree` | `dnf install tree` | `apk add tree` | `pacman -S tree` | `brew install tree` |
| Remove | `apt remove tree` | `dnf remove tree` | `apk del tree` | `pacman -Rs tree` | `brew uninstall tree` |
| Upgrade everything | `apt upgrade` | `dnf upgrade` | `apk upgrade` | `pacman -Syu` | `brew upgrade` |
| Upgrade only one | `apt install tree` | `dnf upgrade tree` | `apk add -u tree` | not a good idea, see below | `brew upgrade tree` |
| What is installed? | `apt list --installed` | `dnf list --installed` | `apk info` | `pacman -Q` | `brew list` |
| List its files | `dpkg -L tree` | `rpm -ql tree` | `apk info -L tree` | `pacman -Ql tree` | `brew list tree` |
| Whose file is this? | `dpkg -S /usr/bin/tree` | `rpm -qf /usr/bin/tree` | `apk info -W /usr/bin/tree` | `pacman -Qo /usr/bin/tree` | `ls -l` shows a link into its folder |

Two things to notice:

- **"Update" and "upgrade" are different.** The first fetches the list of what's available, the second
  installs newer versions. On Debian and Ubuntu you need both, in this order:
  `sudo apt update && sudo apt upgrade`.
- **Not all of them ask first.** `dnf` and `pacman` always show their plan and wait for a yes. `apt install`
  waits only if it needs more than the package you named. `brew` has asked since version 6, `apk` starts at once.
  `apt -s install tree` and `apk add --simulate tree` show the plan and do nothing. When you're asked, read
  the list, above all the part with what will be removed.

There's a page with more about [`apt`](/commands/apt/), [`dnf`](/commands/dnf/) and [`apk`](/commands/apk/).

## Which package has this command?

The package often has another name than the command. `dig`, for example, is in `bind9-dnsutils` on
Debian. If the command is missing, ask the lists:

```sh
apt-file search bin/dig            # Debian, Ubuntu: first install apt-file, then sudo apt-file update
dnf provides '*/bin/dig'           # Fedora, Red Hat
apk search -e cmd:dig              # Alpine
pacman -F dig                      # Arch: first sudo pacman -Fy
```

On Ubuntu and Fedora, typing the missing command often shows the answer as well.

If it's installed and you want to know where it came from, find the file first. `type -P` prints it:

```sh
dpkg -S "$(type -P sort)"
```

```
coreutils: /usr/bin/sort
```

No match? `/bin` and `/usr/bin` are the same folder on current systems, but the package knows only one
of the two names. Try the other one. If that fails too, the file wasn't installed by the package
manager, so it isn't updated by it either.

## What a repository is

A repository is a server with thousands of packages and a signed list of them. Your system has the
addresses of a few, and the keys to check the signatures. So it doesn't matter over which network a
package comes to you: if somebody changed it on the way, it's refused.

| System | The addresses are in |
|---|---|
| Debian, Ubuntu | `/etc/apt/sources.list` and `/etc/apt/sources.list.d/` |
| Fedora, Red Hat | `/etc/yum.repos.d/` |
| Alpine | `/etc/apk/repositories` |
| Arch | `/etc/pacman.conf` |

**Versions look old, and that's intended.** Debian, Ubuntu and Red Hat keep the versions they were
released with and only add security fixes. Your `nginx` may say 1.24 and still have all known holes
closed. Arch and Homebrew deliver the newest version instead, with its new behaviour.

**You can add more repositories**, such as the one of Docker or PostgreSQL. Packages are installed as
root, so whoever runs a repository can do anything on your machine. Add only those of a project you'd
trust that far, and remove them when you no longer need them. An abandoned one is a common reason why
the next big upgrade of the system fails.

## A `.deb` or `.rpm` file

Some projects offer the package itself for download. Let the package manager install it, because it also fetches
what the package needs. The `./` says that you mean a file here, and not a name in the lists:

```sh
sudo apt install ./shelfctl_1.4_amd64.deb
sudo dnf install ./shelfctl-1.4.x86_64.rpm
```

Unless the package adds a repository of its own, you have to fetch new versions yourself.

## `curl … | bash`: read it first

Many projects tell you to paste a line like this one:

```sh
curl -fsSL https://shelfctl.example/install.sh | bash
```

It runs whatever that address delivers at this moment, with all your rights, before you've seen it.
Look for a package first. If there's none, do it in three steps. Download:

```run
curl -fsSL -o install.sh http://shelfctl.test/install.sh
```

Read:

```run
cat install.sh
```

```output
#!/bin/sh
# Installs shelfctl for the current user.
set -eu
mkdir -p "$HOME/bin"
curl -fsS -o "$HOME/bin/shelfctl" http://shelfctl.test/shelfctl
chmod +x "$HOME/bin/shelfctl"
echo 'export PATH="$HOME/bin:$PATH"' >> "$HOME/.bashrc"
echo "shelfctl is installed"
```

Look for `sudo`, for `rm`, for other addresses, and for changes to your settings, such as `.bashrc`
here. This one only writes into your home folder. If you agree, run the file you've read, not the
address:

```run
bash install.sh
~/bin/shelfctl
```

```output
shelfctl is installed
shelfctl 1.4
```

Often you can leave the script out and fetch the program yourself. If the project publishes a checksum,
compare it. That finds a damaged download. It doesn't protect you from a server that was broken into,
if the checksum lies on the same one:

```run
curl -fsS -O http://shelfctl.test/shelfctl -O http://shelfctl.test/shelfctl.sha256
sha256sum -c shelfctl.sha256
```

```output
shelfctl: OK
```

Programs that you install like this, or [from their source](/guides/build-from-source/), get no updates by themselves. Put them into `~/bin` or
`/usr/local/bin`, never over the files of a package in `/usr/bin`, and write down where they came from.

## Snap, Flatpak and the package managers of languages

Snap (from Ubuntu) and Flatpak bring a program together with everything it needs, shut off from the rest
of the system to some degree, and work the same on many distributions. They're good for desktop programs
that should be newer than the distribution's, but need more space. Snaps update themselves; for Flatpak,
run `flatpak update`.

Python, Node and others have their own: `pip`, `npm`, `cargo`. Use them for your projects, inside the
project's folder or a virtual environment. `sudo pip install` changes files that belong to the system's
packages; current Debian and Ubuntu refuse it with [`externally-managed-environment`](/errors/externally-managed-environment/). For a command-line
tool written in Python, use `pipx install`. If you need [a newer version than the distribution has](/howto/newer-version-of-a-program/), there are
tools for that as well.

## In a script or a container

Nobody is there to answer questions, so say yes in advance:

```sh
apt-get update && apt-get install -y --no-install-recommends tree
dnf install -y tree
apk add --no-cache tree
pacman -Syu --noconfirm tree
HOMEBREW_NO_ASK=1 brew install tree
```

If a script needs a program, checking for it is friendlier than installing it unasked:

```sh
command -v tree > /dev/null || { echo "Please install tree first" >&2; exit 1; }
```

[How do I check whether a command is installed?](/howto/is-a-command-installed/) does it for several at once.

## Usual mistakes

- **[`Unable to locate package`](/errors/unable-to-locate-package/)** on a new Debian or Ubuntu, above all in
  a container: the lists are still empty. `sudo apt update` first.
- **[`Could not get lock`](/errors/could-not-get-lock/)**: another update is running, often the automatic one.
  Wait for it. Don't delete the lock file.
- **`sudo brew`.** Homebrew refuses. If you get permission errors without `sudo`, the owner of its folder
  is wrong, not the way you call it.
- **`pacman -Sy tree`** on Arch installs one new program into an old system, which can break it. Upgrade
  everything together: `pacman -Syu tree`.
- **Copying commands made for another system.** `apt` on Fedora or `yum` on Ubuntu isn't there, or does
  nothing useful. The names of packages differ as well: `apache2` on Debian is `httpd` on Fedora.
- **Deleting a package's files with `rm`.** The package manager still believes they're there. Use its
  own command to remove them.
- **Stopping an upgrade halfway** with Ctrl+C, or by closing the window. On a server, run upgrades inside
  [`tmux`](/commands/tmux/). If it has happened on Debian: `sudo dpkg --configure -a`.
