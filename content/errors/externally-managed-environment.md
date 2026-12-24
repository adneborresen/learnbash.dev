---
title: "externally-managed-environment"
description: "pip refuses to install, because the system's Python belongs to apt. What to type instead: a virtual environment, pipx or apt, with scripts, cron and Docker."
category: Running commands
keywords: ["error: externally-managed-environment", "This environment is externally managed", "break-system-packages", pip install not working, python3 -m venv, pipx, "ensurepip is not available", PEP 668, "sudo pip install", "ModuleNotFoundError: No module named", pip install, python venv]
related: [howto/newer-version-of-a-program, guides/package-managers, guides/bash-or-python, commands/apt, errors/permission-denied]
exercises: []
---

## What it means

```
$ pip install rich
error: externally-managed-environment

× This environment is externally managed
╰─> To install Python packages system-wide, try apt install
    python3-xyz, where xyz is the package you are trying to
    install.
…
```

Parts of Ubuntu and Debian are written in Python themselves, and their Python packages come with `apt`. If `pip` put other versions
in between, those parts could stop working. So `pip` refuses, with `sudo` and with `--user` too. This is so since Debian 12 and
Ubuntu 23.04, and with the Python of Homebrew on a Mac.

Nothing is broken. Your package only needs another place. (The Python examples ran on Ubuntu 24.04 and 26.04, not on this practice
machine.)

| You need | Type |
|---|---|
| a package for a program that you write | [a virtual environment](#for-a-project-a-virtual-environment) |
| a finished program, such as `httpie` | [`pipx install httpie`](#for-a-finished-program-pipx) |
| a common package for a small script | [`sudo apt install python3-requests`](#a-common-package-apt) |

## For a project: a virtual environment

That's a folder with a Python of its own, and with packages that nobody else sees:

```sh
sudo apt install python3-venv       # once
cd ~/shop
python3 -m venv .venv
.venv/bin/pip install rich
.venv/bin/python report.py
```

`.venv` is the name of the folder. The last two lines use the `pip` and the `python` in it, and that's the whole trick.

If you don't want to type the path each time, *activate* the environment. Until you type `deactivate` or close the terminal, `python`
and `pip` are the ones in the folder. The prompt shows `(.venv)`:

```
$ source .venv/bin/activate
(.venv) $ type python
python is /home/ada/shop/.venv/bin/python
(.venv) $ deactivate
```

To begin again, delete the folder and make a new one: `rm -r .venv`. Your own files aren't in there. So don't put it into Git
either, but write down what you installed, with `.venv/bin/pip freeze > requirements.txt`. On another machine,
`.venv/bin/pip install -r requirements.txt` brings the same packages.

## In a script, in cron, as a service

Don't activate anything there. Give the full path of the Python in the folder, and it finds its packages:

```
0 7 * * * /home/ada/shop/.venv/bin/python /home/ada/shop/report.py
```

Or write it into the first line of the program, `#!/home/ada/shop/.venv/bin/python`, and make the file executable.

## For a finished program: pipx

`pipx` makes an environment for each program, and puts the program itself where you can call it:

```sh
sudo apt install pipx
pipx ensurepath                     # once. Then open a new terminal
pipx install httpie
```

Later, `pipx upgrade-all` gets the newer versions.

## A common package: apt

Many packages are there for `apt` too, with `python3-` in front of the name. They are older, but every Python script on the machine
can use them, and they get security updates with the rest of the system:

```sh
apt-cache search --names-only '^python3-req'
sudo apt install python3-requests
```

## In a Docker image

An image often holds only one program, and it doesn't matter there. The official `python` images allow `pip` anyway. In an image with
Ubuntu or Debian, make a `.venv` as above, or use the option of the next section.

## '--break-system-packages'

With it, `pip` does as you say:

```sh
pip install --break-system-packages rich
```

Without `sudo`, the package lands in your own folder `~/.local`. That breaks no program of the system for others, but one that *you*
start may find the wrong version there. **Don't use it with `sudo` on a machine that you need.** What it replaces belongs to `apt`,
and a mistake there can take tools of the system with it.

If you have used it and want it gone, `pip` needs the option again: `pip uninstall --break-system-packages rich`.

## Usual mistakes

- **`ensurepip is not available`.** The package `python3-venv` is missing. Install it, and run `python3 -m venv .venv` again.
- **`ModuleNotFoundError: No module named 'rich'`** although you have just installed it. The script was started with the Python of
  the system. Use `.venv/bin/python`.
- **`sudo` in front of `pip` in an environment.** `sudo` doesn't know about the activated environment, and takes the `pip` of the system.
- **Moving or renaming the folder.** The programs in `.venv/bin` have its old path in their first line. Make it anew.
- **Deleting the file `EXTERNALLY-MANAGED`,** as some answers on the web suggest. That's `--break-system-packages` for ever, and for
  everybody on the machine.
