---
title: How do I get a newer version than apt has?
description: "Newer Node.js, Python or any other program on Ubuntu and Debian: nvm, uv, the project's own packages, a container. And why the old version is often fine."
category: Programs and the machine
keywords: [install node on ubuntu, install nodejs linux, update node, nvm, "nvm: command not found", install newer python, uv python install, apt package too old, latest version ubuntu, install go on linux, upgrade node version, "npm EACCES permission denied", appimage, snap]
related: [guides/package-managers, commands/apt, guides/build-from-source, howto/hold-or-downgrade-a-package, errors/unable-to-locate-package, guides/docker-basics, howto/is-a-command-installed]
exercises: []
---

First look at what there is. `apt policy` shows the version that `apt` would install:

```sh
apt policy nodejs
```

```
nodejs:
  Installed: (none)
  Candidate: 18.19.1+dfsg-6ubuntu5
  …
```

That's Ubuntu 24.04. A distribution chooses its versions once and keeps them until its next release: 26.04 has Node.js 22. In between, there are only
corrections. For programs that you just use, that's good. For a language in which you write programs, you often want to choose the version yourself.

| You need | Take |
|---|---|
| Node.js | [`nvm`](#node-js-nvm) |
| Python | [`uv`](#python-uv) |
| a service, such as a database | [a container](/guides/docker-basics/), or the packages of the project |
| any other program | [the project's own packages](#any-other-program-the-projects-own-packages) |
| a single command for a moment | a container: `docker run --rm node:26 node --version` |

We ran the examples for Node.js and Python on Ubuntu 24.04.

## Node.js: nvm

`nvm` puts any number of versions into your home folder, without `sudo`. On [its page](https://github.com/nvm-sh/nvm#installing-and-updating) stands
the line for the newest version. Download the script and [look at it](/guides/package-managers/#curl-bash-read-it-first), then run it:

```sh
curl -fsSL -o install.sh https://raw.githubusercontent.com/nvm-sh/nvm/v0.42.0/install.sh
less install.sh
bash install.sh
```

It adds three lines to `~/.bashrc`. Open a new terminal, and install the version with long support:

```sh
sudo apt install libatomic1
nvm install --lts
node --version
```

```
v26.15.1
```

Since version 25, Node.js needs the small library `libatomic1`, and Ubuntu 24.04 on a server doesn't have it. Without it, `node` says
`error while loading shared libraries: libatomic.so.1`.

`nvm install 24` adds another one, `nvm use 24` changes to it in this terminal, and `nvm alias default 24` for all new ones. If a file `.nvmrc` with the
number is in the folder of the project, `nvm use` alone is enough.

**Services and cron jobs don't find this `node`, and neither do the scripts that they start**: they don't read
[`~/.bashrc`](/guides/startup-files/). A script that you start in your terminal does find it. Give them the whole path, which
`which node` shows, such as `/home/ada/.nvm/versions/node/v26.15.1/bin/node`. On a server that runs one program in one version, a [container](/guides/docker-basics/) or the packages of the company
NodeSource are simpler.

## Python: uv

Never replace the `python3` of the system. `apt` and other programs of Ubuntu are written for exactly this version. Install the other one beside it:

```sh
sudo apt install pipx
pipx install uv
pipx ensurepath
```

Open a new terminal. Then:

```sh
uv python install 3.14
python3.14 --version
python3 --version
```

```
Python 3.14.11
Python 3.12.3
```

The new one is `python3.14`, and `python3` is still that of the system. For a project, make a virtual environment with it. Inside, `python` is the
new version. There's no `pip` in it: install packages with `uv pip install NAME`.

```sh
uv venv --python 3.14
source .venv/bin/activate
python --version
```

```
Python 3.14.11
```

## Any other program: the project's own packages

Many projects have packages for Ubuntu, Debian and Fedora, for example Docker, PostgreSQL and Grafana. Not all do: Go has only an archive for
`/usr/local`, and the packages for Node.js come from a company, NodeSource. The page "Install on Linux" of the project says how. Mostly there
are three steps: save the key of the project, add the address of its packages in `/etc/apt/sources.list.d/`, and install with `apt`. From then on, `sudo apt upgrade`
updates them with all the others. The [automatic updates](/howto/install-updates-automatically/) leave them out, unless you allow it.

You trust the project like Ubuntu itself, because its packages are installed as root. So take the instructions from its own website, not from a
blog. If `apt update` complains later, see [Failed to fetch](/errors/failed-to-fetch/).

More ways:

- **One finished file**, on its download page or under "Releases" on GitHub: `sudo install -m 755 tool /usr/local/bin/`. Updates are up to you.
- **An AppImage**, for programs with a window: also a single file. `chmod +x NAME.AppImage`, then start it with `./NAME.AppImage`. If it complains
  about `libfuse.so.2`: `sudo apt install libfuse2t64` (`libfuse2` before Ubuntu 24.04).
- **`sudo snap install NAME`** on Ubuntu, for some programs. It updates itself.

## Is it the right one now?

```sh
type -a node
```

```
node is /home/ada/.nvm/versions/node/v26.15.1/bin/node
node is /usr/bin/node
node is /bin/node
```

The first line is the one that runs. (`/bin` is only a link to `/usr/bin`.) [Where commands come from](/guides/where-commands-come-from/) explains the order. If Bash still starts the old one,
`hash -r` makes it look again.

## Usual mistakes

- **`nvm: command not found`** right after the installation. This terminal has read `~/.bashrc` before the new lines were in it. Open a new one.
- **`sudo npm install -g …`** with a Node.js from `nvm`: `sudo` finds none, or the old one of the system. You don't need `sudo` there, because all of it is in your home folder.
- **Packages of a newer Ubuntu or Debian** in the list of sources. They bring the newer basic library with them, and in the end half of
  the system. That's hard to undo.
- **A newer version "for security".** Often it isn't needed: distributions put the corrections into the old version, so nginx `1.24.0-2ubuntu7.23` isn't
  the `1.24.0` of the project. But look first: `apt policy nodejs` shows only `noble/universe`, and no line with `noble-security`. So there was no
  correction since the release. For programs in `universe`, they often come only with Ubuntu Pro, or not at all. And a program from another source gets
  corrections only if you look after it.
