---
title: How do I answer a program's questions from a script?
description: "Let a script run without anybody at the keyboard: the option that stops the questions, yes, answers through a pipe, and expect for passwords."
category: Inside a script
keywords: [answer yes automatically, auto yes, "yes | command", noninteractive, DEBIAN_FRONTEND, expect script, pipe input to a script, answer prompts in bash, silent install, sshpass, BatchMode, "sudo -n", yes]
related: [howto/ask-yes-or-no, howto/ask-for-a-password, howto/keep-passwords-out-of-scripts, guides/ssh-keys, errors/a-terminal-is-required, errors/host-key-verification-failed, syntax/here-document, guides/cron]
exercises: [one-line-of-input, your-own-key, log-in-with-a-key]
setup: |
  cat > setup-shop.sh <<'EOS'
  #!/bin/bash
  read -r -p "Name of the shop: " name
  read -r -p "Port [8080]: " port
  read -r -p "Delete the old orders? [y/N] " answer
  echo "name=$name port=${port:-8080} delete=${answer:-n}"
  EOS
---

First look for an option that stops the questions. Most programs have one:

| Program | Without questions |
|---|---|
| `apt-get`, `dnf` | `sudo apt-get install -y nginx` |
| `ssh-keygen` | `ssh-keygen -q -N '' -f backup-key` (asks only if the file `backup-key` exists) |
| `ssh`, `scp` | `ssh -o BatchMode=yes web01 uptime` fails instead of asking |
| `sudo` | `sudo -n systemctl restart nginx` fails instead of asking |

For others, search the help: `PROGRAM --help | grep -iE 'yes|batch|force|assume|interactive'`.

**An answer given in advance is given to every question, also to one you've never seen.** With `yes |` in front, `ssh-keygen` replaces
your old `backup-key`, and you can't log in with it any more. So run a command by hand once, and read what it asks. For `apt-get`, `-s`
instead of `-y` shows what would happen and does nothing.

## apt still asks

`-y` answers the questions of `apt-get` itself. Some packages have questions of their own, about a mail server or the keyboard. This
variable makes them take their default answers. Write it behind `sudo`, which doesn't pass on yours:

```sh
sudo DEBIAN_FRONTEND=noninteractive apt-get install -y postfix
```

One question is left. If an update brings a new version of a settings file that you've changed, `dpkg` asks which one to keep. In a
script nobody answers, and the update stops half-way: `end of file on stdin at conffile prompt`. This option keeps your file, and puts
the new one next to it, with the ending `.dpkg-dist`:

```sh
sudo DEBIAN_FRONTEND=noninteractive apt-get upgrade -y -o Dpkg::Options::=--force-confold
```

## yes and no

`yes` prints `y` again and again, until nobody reads it any more. `yes n` prints `n`. It's for programs without an option:

```run
touch old.log older.log
yes | rm -i old.log older.log; echo
```

```output
rm: remove regular empty file 'old.log'? rm: remove regular empty file 'older.log'? 
```

With `set -o pipefail`, this counts as a failure with status 141, because `yes` is stopped by force at the end. Write
`rm -i old.log < <(yes)` there.

## Different answers

One line for each question, in the right order. An empty line is like Enter alone, and takes the default. The script here asks for a
name, a port, and whether to delete the old orders. Look what `yes` does with it:

```run
printf '%s\n' 'Lamps & more' '' n | bash setup-shop.sh
bash setup-shop.sh <<END
Lamps & more
9090
n
END
yes | bash setup-shop.sh
```

```output
name=Lamps & more port=8080 delete=n
name=Lamps & more port=9090 delete=n
name=y port=y delete=y
```

The program can't know what you meant, it takes the next line. If a new version asks one more question, all answers move by one.

## Passwords

`echo "$password" | ssh web01` doesn't work. `ssh` asks all the same, because it reads a password from the terminal itself
(`/dev/tty`), not from the pipe. These are the better ways:

- **SSH: a key.** `ssh-copy-id web01` once, and no script needs the password again. [SSH keys step by step](/guides/ssh-keys/).
- **sudo: a rule** that allows one command [without a password](/errors/a-terminal-is-required/). Or root's crontab runs the script.
- **Other programs:** an option such as `--password-stdin` or `--password-file`.

If a device accepts nothing but a password, `sshpass` types it for you, out of a file that only you can read:

```sh
chmod 600 router-password
sshpass -f router-password ssh admin@router uptime
```

Log in by hand once before. Otherwise `ssh` asks whether it's the right device, and `sshpass` gives up without a message. Don't write
`sshpass -p SECRET`: a password in a command stays in your history.

## A real conversation: expect

`expect` waits for a certain text, then types an answer, as a person would. That also works with questions for passwords.
`sudo apt install expect`, then save this as `ask-router.exp`:

```tcl
#!/usr/bin/expect -f
# Logs in and asks how long the device has been running.
set timeout 20
spawn ssh admin@router
expect_after {
  timeout { puts stderr "\nno answer"; exit 1 }
  eof     { puts stderr "\nthe connection was closed"; exit 1 }
}
expect "password: "
send -- "$env(PASSWORD)\r"
expect {
  "password: " { puts stderr "\nwrong password"; exit 1 }
  "$ "
}
send -- "uptime -p\r"
expect "$ "
send -- "exit\r"
expect eof
exit [lindex [wait] 3]
```

`PASSWORD="$(< router-password)" expect ask-router.exp` prints the whole conversation:

```
spawn ssh admin@router
admin@router's password: 
admin@router:~$ uptime -p
up 16 hours, 35 minutes
admin@router:~$ exit
logout
Connection to router closed.
```

`\r` is the Enter key. The part `expect_after` is important: without it, `expect` gives up waiting after a while and **types the next
answer all the same**. The last line passes on the exit status of `ssh`.

(`expect`, `sshpass` and `apt-get` aren't on this practice machine. We ran them on Ubuntu 24.04 and 26.04. "router" was another Ubuntu.)

## Usual mistakes

- **`sudo: a password is required`** or `interactive authentication is required`, from a script or from cron. There's nobody to ask.
  See the rule above.
- **`-y` everywhere.** In `apt-get autoremove -y` or `docker system prune -f`, the question was your last chance to read the list.
- **It works by hand, and at night it doesn't.** cron gives a script no keyboard and no terminal. Each `read` fails at once and leaves
  its variable empty, and `ssh` and `sudo` give up. Try it under the same conditions: `setsid -w ./nightly.sh < /dev/null`.
- **Your own script asks.** Give it an [option `--yes`](/howto/ask-yes-or-no/).
