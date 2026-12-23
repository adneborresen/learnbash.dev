---
title: "setlocale: LC_ALL: cannot change locale"
description: A program should use a language that isn't installed on this machine. Often ssh sent the setting along from your own computer.
category: Running commands
keywords: ["cannot change locale", "perl: warning: Setting locale failed", "Please check that your locale settings", "Falling back to the standard locale", "Cannot set LC_CTYPE to default locale", "Cannot set LC_ALL to default locale", "Error: invalid locale settings", "unsupported locale setting", "locale docker", "locale ssh mac", "install language linux"]
related: [syntax/environment-variables, commands/ssh, howto/shortcuts-for-ssh, guides/first-hour-on-a-server, guides/scripts-in-containers-and-ci]
exercises: [pass-it-on]
---

## What it means

A locale is a set of rules for one language and country: how dates look, how words are sorted, which characters exist. Variables such as
`LANG` and `LC_ALL` say which one to use. Here they name one that this machine doesn't have:

```
-bash: warning: setlocale: LC_ALL: cannot change locale (de_DE.UTF-8)
```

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

It's only a warning, and the command still runs. But it uses the simplest rules, called `C`: messages are in English, and letters such as `ü`
may count as two characters or appear as `\303\274`. (This practice machine accepts every name without a word, so its messages are from an
Ubuntu server.)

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

`LANG` is the general setting. `LC_TIME`, `LC_COLLATE` and others replace it for one area, dates or sorting. `LC_ALL` beats all of
them. The name in the warning must be in the list. `utf8` and `UTF-8` are the same there.

## It came with ssh

A new server, and the warning at every login: then the setting comes from your own computer. On Ubuntu, Debian and a Mac, `ssh` is set up to
send these variables, and most servers accept them. Look for `SendEnv`:

```sh
grep -r SendEnv /etc/ssh/ssh_config*
```

```
/etc/ssh/ssh_config:    SendEnv LANG LC_*
```

You can add the language to the server, as below. Or send something that every server knows. In `~/.ssh/config` on your own computer:

```
Host web01
    SetEnv LC_ALL=C.UTF-8
```

From a Mac, it may also be `LC_CTYPE=UTF-8`, a name that Linux doesn't know at all. No language you install helps against that one, but the lines
above do.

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

`sudo dpkg-reconfigure locales` does the same with a menu, and also asks for the default of the whole machine. On Arch,
the file and `locale-gen` are the same.

On Fedora and Red Hat, a language is a package: `sudo dnf install glibc-langpack-de`.

Then log in again. To change the default for everybody, use one that's in `locale -a`:

```sh
sudo update-locale LANG=de_DE.UTF-8           # Debian, Ubuntu
sudo localectl set-locale LANG=de_DE.UTF-8    # others with systemd
```

## In a Dockerfile

The images of Debian and Ubuntu contain no languages, only `C.UTF-8`. That's nearly always enough: it knows all characters, and speaks
English.

```dockerfile
ENV LANG=C.UTF-8
```

The warning appears when there's an `ENV LC_ALL=en_US.UTF-8` without the language. If a program really needs one, for German dates for instance:

```dockerfile
RUN apt-get update && apt-get install -y locales \
  && sed -i 's/^# *de_DE.UTF-8/de_DE.UTF-8/' /etc/locale.gen \
  && locale-gen
ENV LANG=de_DE.UTF-8
```

Alpine never shows the warning, because its C library accepts every name. It doesn't translate anything, though.

## For one command

To be rid of it at once, set the variable for this command, or for the rest of the session:

```sh
LC_ALL=C.UTF-8 sudo -E apt install tree
export LC_ALL=C.UTF-8
```

## Usual mistakes

- **`export LC_ALL=…` in `~/.bashrc`** with a language that isn't there. Then the warning comes from your own file, also after you've
  repaired everything else. `grep -n 'LC_\|LANG' ~/.bashrc ~/.profile` finds it.
- **`SendEnv -LC_*` in `~/.ssh/config`.** The file of the system is read after yours, and adds them again. `SetEnv` works.
- **`LC_ALL` for good.** It beats every other setting, so nobody can choose another sorting any more. Set `LANG`, and keep `LC_ALL`
  for single commands.
- **Leaving it, because it's only a warning.** In a cron job, it's sent to you by mail each time, and in a script, `$(command 2>&1)`
  has it in the result.
