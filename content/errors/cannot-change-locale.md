---
title: "setlocale: LC_ALL: cannot change locale"
description: A program should use a language that isn't installed on this machine. Often ssh sent the setting along from your own computer.
category: Running commands
keywords: ["cannot change locale", "perl: warning: Setting locale failed", "Please check that your locale settings", "Falling back to the standard locale", "Cannot set LC_CTYPE to default locale", "Cannot set LC_ALL to default locale", "Error: invalid locale settings", "unsupported locale setting", "locale docker", "locale ssh mac", "install language linux"]
related: [syntax/environment-variables, commands/ssh, howto/shortcuts-for-ssh, guides/first-hour-on-a-server, guides/scripts-in-containers-and-ci, guides/characters-and-bytes]
exercises: [pass-it-on]
---

## What it means

A locale is a set of rules for one language and country: how dates look, how words are sorted, which characters exist.
Variables such as `LANG` and `LC_ALL` say which one to use. Here they name one that this machine doesn't have:

```
-bash: warning: setlocale: LC_ALL: cannot change locale (de_DE.UTF-8)
```

Newer versions of Bash add `: No such file or directory`. What's missing is the file with the rules of this language.

Perl says it at greater length, for example whenever you install something with `apt`:

```
perl: warning: Setting locale failed.
perl: warning: Please check that your locale settings:
	LANGUAGE = (unset),
	LC_ALL = "de_DE.UTF-8",
	LANG = (unset)
    are supported and installed on your system.
perl: warning: Falling back to the standard locale ("C").
```

It's only a warning, and the command still runs. But it uses the simplest rules, called `C`: messages are in English,
and letters such as `ü` may count as two characters or appear as `\303\274`. A program in Python is stricter. It can stop
with `locale.Error: unsupported locale setting`. (This practice machine accepts every name without a word, so these
messages are from an Ubuntu server.)

## Look at both sides

This shows what is asked for:

```run
env | grep -E '^(LANG|LC_)' | sort
```

```output
LANG=C.UTF-8
LC_COLLATE=C
```

And this shows what the machine has:

```sh
locale -a
```

```
C
C.utf8
POSIX
```

`LANG` is the general setting. `LC_TIME`, `LC_COLLATE` and others replace it for one area, here dates and sorting.
`LC_ALL` beats all of them. The warning goes away when the name in it is also in the list. `utf8` and `UTF-8` are the
same there.

## It came with ssh

A new server, and the warning at every login: then the setting usually comes from your own computer. On Ubuntu, Debian
and a Mac, `ssh` is set up to send these variables, and most servers accept them. Look for `SendEnv` on your side:

```sh
grep -r SendEnv /etc/ssh/ssh_config*
```

```
/etc/ssh/ssh_config:    SendEnv LANG LC_*
```

You can add the language to the server, as below. Or send something that nearly every server knows. In `~/.ssh/config` on
your own computer:

```
Host web01
    SetEnv LC_ALL=C.UTF-8
```

`LC_ALL` beats whatever else is sent along. From a Mac, that may also be `LC_CTYPE=UTF-8`, a name that Linux doesn't
know at all. No language you install helps against that one, but the lines above do.

## Install the language

On Debian and Ubuntu, remove the `#` in front of its line in `/etc/locale.gen`, then let the system create it:

```sh
sudo apt install locales
sudo sed -i 's/^# *de_DE.UTF-8/de_DE.UTF-8/' /etc/locale.gen
sudo locale-gen
```

```
Generating locales (this might take a while)...
  de_DE.UTF-8... done
Generation complete.
```

On Ubuntu, `sudo locale-gen de_DE.UTF-8` does the last two steps in one. `sudo dpkg-reconfigure locales` has a menu, and
also asks for the default of the whole machine. On Arch, the file and `locale-gen` are the same as here.

On Fedora and Red Hat, a language is a package: `sudo dnf install glibc-langpack-de`.

Then log in again. To change the default for everybody, use one that's in `locale -a`:

```sh
sudo update-locale LANG=de_DE.UTF-8           # Debian, Ubuntu
sudo localectl set-locale LANG=de_DE.UTF-8    # others with systemd
```

## In a Dockerfile

The images of Debian and Ubuntu contain no languages, only `C.UTF-8`. That's nearly always enough: it knows all
characters, and speaks English.

```dockerfile
ENV LANG=C.UTF-8
```

The warning appears when there's an `ENV LC_ALL=en_US.UTF-8` without the language. If a program really needs one, for
German dates for instance:

```dockerfile
RUN apt-get update && apt-get install -y locales \
  && sed -i 's/^# *de_DE.UTF-8/de_DE.UTF-8/' /etc/locale.gen \
  && locale-gen
ENV LANG=de_DE.UTF-8
```

Alpine never shows the warning, because its C library accepts every name. By itself, it doesn't translate anything, though.

## For one command

To be rid of it at once, set the variable for this command, or for the rest of the session:

```sh
LC_ALL=C.UTF-8 sudo apt install tree
export LC_ALL=C.UTF-8
```

## Usual mistakes

- **`export LC_ALL=…` in `~/.bashrc`** with a language that isn't there. Then the warning comes from your own file,
  also after you've repaired everything else. `grep -n 'LC_\|LANG' ~/.bashrc ~/.profile` finds it.
- **`SendEnv -LC_*` in `~/.ssh/config`.** The file of the system is read after yours, and adds them again. `SetEnv`
  works.
- **`LC_ALL` for good on your own computer.** It beats every other setting, so `LANG`, `LC_TIME` and `LC_COLLATE` have no
  effect any more. Set `LANG`, and keep `LC_ALL` for single commands.
- **Leaving it, because it's only a warning.** In a script, `$(command 2>&1)` has it in the result.
