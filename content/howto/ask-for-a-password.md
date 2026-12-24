---
title: How do I ask for a password in a script?
description: Read a password with read -s so that it doesn't show on the screen, check it by asking twice, and pass it on without exposing it.
category: Inside a script
keywords: [hidden input, read password bash, hide typing, "read -s", input without echo, password prompt, secret input, stty -echo]
related: [howto/keep-passwords-out-of-scripts, howto/ask-yes-or-no, commands/read, howto/make-a-password, howto/answer-questions-automatically, howto/menu-with-windows]
exercises: [ask-the-user]
---

```sh
IFS= read -r -s -p "Password: " password
echo >&2
```

`-s` hides what's typed, `-p` shows the question. Afterwards the password is in `$password`. With the empty
`IFS` and `-r`, spaces at the ends and backslashes stay part of it. The `echo` ends the line, because the Enter
of the person isn't shown either. It writes to the error output, where `read` writes its question too, so
nothing of this gets into the script's result.

```run
cat > unlock.sh <<'END'
#!/bin/bash
set -euo pipefail
IFS= read -r -s -p "Password: " password
echo >&2
if [[ -z $password ]]; then
  echo "No password given." >&2
  exit 1
fi
echo "Thank you, that's ${#password} characters."
END
bash unlock.sh <<< 'correct horse'
```

```output

Thank you, that's 13 characters.
```

The password comes from `<<<` here, so that the example runs by itself. Start `bash unlock.sh` without it to
type one. There are no stars: `read` has no option for them. `ssh` shows nothing either.

## Choose a new password: ask twice

Nobody sees a typing mistake in a hidden password. For a new one, compare two answers:

```run
cat > new-password.sh <<'END'
#!/bin/bash
set -euo pipefail
while true; do
  IFS= read -r -s -p "New password: " password; echo >&2
  IFS= read -r -s -p "Once more: " again; echo >&2
  if [[ -n $password && $password == "$again" ]]; then break; fi
  echo "Empty, or not the same twice. Please try again." >&2
done
echo "Password set."
END
printf '%s\n' lamp-71 lamp-17 lamp-71 lamp-71 |
  bash new-password.sh 2>&1 | grep .
```

```output
Empty, or not the same twice. Please try again.
Password set.
```

The loop also ends when there's nobody to answer: `read` fails, and `set -e` stops the script.

## Pass it on

Give the password to a program through its input, never as an argument, which everybody on the machine can see
with `ps`:

```sh
printf '%s' "$password" | docker login --username ada --password-stdin
```

`printf` is part of Bash, so it doesn't appear in the list of processes. Look in the program's manual for
`--password-stdin`, `--password-file` or similar.

Many programs ask by themselves, hidden and safely: `sudo`, `ssh`, `mysql -p`. Let them.

## When the script gets its input from a pipe

In `cat orders.csv | ./import.sh`, `read` would take the first order for the password. Read from the terminal
itself:

```sh
IFS= read -r -s -p "Password: " password < /dev/tty
```

## Usual mistakes

- **A script for cron** has nobody to ask. [Keep the password in a file](/howto/keep-passwords-out-of-scripts/)
  that only you can read.
- **`read -s` in `sh`** gives `Illegal option -s` on Debian and Ubuntu. Use `#!/bin/bash`.
- **`echo "$password"`** for testing puts it on the screen and into the logs. Print the length, as above.
- **`set -x`** shows every value, passwords too. Switch it off with `set +x` before the question.
