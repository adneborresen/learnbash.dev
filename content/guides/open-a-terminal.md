---
title: Open a terminal
description: How to get Bash on Windows with WSL, on macOS and on Linux, or in your browser, and how to check that it works.
category: Start here
keywords: [install bash, bash on windows, wsl, git bash, mac terminal, command prompt, linux terminal, online terminal, termux, chromebook linux, bash on ipad, bash on android]
related: [guides/what-is-linux, guides/first-ten-commands, guides/terminal-shell-bash, guides/keyboard-shortcuts, guides/bash-sh-zsh, guides/install-linux, howto/type-special-characters, howto/open-a-file-from-the-terminal]
exercises: [look-around]
---

You need a window in which you can type commands, and a computer that understands them. Linux has
both. macOS has both with small differences. Windows needs one installation. This site needs
nothing.

| You have | Do this |
|---|---|
| Any computer, right now | Press Run next to an example on this page |
| Windows 10 or 11 | Install [WSL](#windows): `wsl --install` |
| macOS | Open the app called Terminal, then read [about its old Bash](#macos) |
| Linux | Open the app called Terminal, often with Ctrl+Alt+T |
| A phone, a tablet or a Chromebook | Use this site, or [an app](#a-phone-a-tablet-a-chromebook) |

## On this site

Press Run. A terminal opens with a Linux machine that runs inside your browser:

```run
echo "Hello from $(uname -s)"
```

```output
Hello from Linux
```

It has Bash 5 and the same tools as most servers. It isn't connected to the internet and can't see
the files on your computer, so nothing you type there can damage anything. When you reload the page,
it starts again from the beginning. The [playground](/playground/) is the same machine with an
editor next to it.

That's enough to learn with. For your own files you need a terminal on your own computer.

## Windows

Windows has its own command lines, Command Prompt and PowerShell. They use other commands. To get
Bash, install the Windows Subsystem for Linux (WSL): a real Linux that runs inside Windows 10
(version 2004 or later) and Windows 11.

1. Right-click the Start button and open Terminal (Admin) or PowerShell (Admin).
2. Type `wsl --install` and press Enter. This installs WSL and Ubuntu.
3. Restart the computer when it asks you to.
4. Open Ubuntu from the Start menu. The first time, it asks for a user name and a password for
   Linux. They don't have to be the ones you use for Windows. Nothing appears while you type the
   password: that's normal.

From then on, Ubuntu in the Start menu, or `wsl` in PowerShell, opens Bash. Update the programs in
it now and then:

```sh
sudo apt update && sudo apt upgrade
```

**Where are my files?** Linux sees the drives of Windows under `/mnt`: `C:\Users\Ada` is
`/mnt/c/Users/Ada`. Windows sees the files of Linux in Explorer under `\\wsl.localhost\Ubuntu`
(`\\wsl$\Ubuntu` in older versions), and `explorer.exe .` opens the current folder there. Keep what
you work on in your Linux home folder: it's much faster than `/mnt/c`.

**Line endings.** Some Windows editors end lines in a way that Bash doesn't understand. A script
saved like that fails with [bad interpreter](/errors/bad-interpreter/) or
`$'\r': command not found`. Set the editor to LF line endings.

### Git Bash

If you installed Git for Windows, you also have Git Bash. It's Bash 5 with a small set of tools,
made for using Git. It's fine for a first look and small scripts. It isn't Linux: there's no `apt`,
no `sudo` the way Linux has it, no Linux users or processes, and permissions work differently. If
you can install WSL, use that.

## macOS

Press Cmd+Space, type `terminal` and press Enter. What starts isn't Bash but its relative zsh, which
has been the standard on Macs since 2019. For single commands you will hardly notice.

macOS also has Bash, but an old one: version 3.2, first released in 2006. It lacks associative
arrays, `mapfile`, `${name^^}` and more. For a current one, install [Homebrew](https://brew.sh) and
then:

```sh
brew install bash
bash
```

The first line installs Bash 5, the second starts it in this window. In scripts, begin with
`#!/usr/bin/env bash`, which finds the new one; `#!/bin/bash` is always the old one.

The other tools differ a little too, because they come from BSD and not from GNU. `sed -i` needs an
extra argument, for example, and `date -d tomorrow` doesn't work. `brew install coreutils gnu-sed`
adds the GNU versions as `gdate`, `gsed` and so on. The [guide to Bash and its
relatives](/guides/bash-sh-zsh/) has more.

## Linux

Look for an app called Terminal or Konsole. On Ubuntu and many others, Ctrl+Alt+T opens it. The
shell in it is nearly always Bash.

## A phone, a tablet, a Chromebook

This site works in their browsers too, with a row of the keys that the screen keyboard lacks. If you want a terminal of its own:

| You have | Install |
|---|---|
| Android | [Termux](https://termux.dev), a terminal with Bash and its own `pkg install`. Its makers recommend the version from F-Droid or GitHub, not an old one from the Play Store |
| iPhone, iPad | iSH from the App Store: a small Alpine Linux. It's slow, and begins with `sh`. `apk add bash` adds Bash |
| Chromebook | A real Debian that is built in. In the settings, look for "Linux development environment" under "About ChromeOS", "Developers", and turn it on. A school or a company may have switched it off |

For more than a few lines you want a keyboard. (This table comes from the descriptions of these programs; we haven't tried them.)

## A server

On a server there's no screen to open an app on. You connect to it from a terminal you already have:

```sh
ssh ada@web01.example.com
```

What you type now runs on the server, until you type `exit`. The [guide to SSH
keys](/guides/ssh-keys/) explains how to log in without a password.

## Check that it's Bash

The terminal shows a prompt when it's ready for a command. On many machines it looks like this:

```sh
learner@learnbash:~$
```

That's your user name, the name of the computer, the folder you're in (`~` is your home folder) and
a `$`. You type after the `$`. When an example on the web starts with `$`, don't type that sign.

This prints a version number if it's Bash, and an empty line otherwise:

```run
echo "$BASH_VERSION"
```

```output
5.…
```

The first number is the one that counts. 5 is current, and 4 is fine for nearly everything on this
site.

## If it doesn't work

- **`wsl` isn't recognised**, or `wsl --install` only prints a help text: Windows is too old, or WSL
  is there already. Run Windows Update, then try `wsl --install -d Ubuntu`.
- **WSL complains about virtualisation.** It's switched off in the computer's firmware settings
  (BIOS or UEFI). Look for "virtualisation", "VT-x" or "SVM" there.
- **Nothing happens when you type a password.** It's being read. Type it to the end and press Enter.
- **There's no prompt, only an empty line.** A command is still running or waiting. Press Ctrl+C.
- **You can't find `|`, `~` or `\` on your keyboard.** See [where they are on it](/howto/type-special-characters/).

Next: [the first ten commands](/guides/first-ten-commands/), then [your first script](/guides/your-first-script/).
