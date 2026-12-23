---
title: How do I make a random password?
description: "Create a random password on the command line or in a script, from letters and digits, and store it so that only you can read it."
category: Numbers and dates
keywords: [generate password, random string, random characters, password generator, secret key, token, /dev/urandom, openssl rand, passphrase, "/dev/random"]
related: [syntax/random, commands/tr, commands/shuf, howto/keep-passwords-out-of-scripts, howto/ask-for-a-password]
exercises: [normalise-case, use-a-result]
setup: |
  printf '%s\n' anchor basket copper dinner engine forest garden hammer island jacket kettle ladder > words.txt
---

```run
LC_ALL=C tr -dc 'A-Za-z0-9' < /dev/urandom | head -c 20; echo
```

```output
…
```

`/dev/urandom` never ends and gives random bytes from the kernel, good enough for passwords and keys. (`/dev/random` gives the same today. It's from the
time when people thought that randomness could run out.) `tr -dc`
deletes everything that is *not* a letter or a digit, and `head` stops after 20 characters. `echo` only adds the
line break. Twenty such characters can't be guessed by trying.

To allow other signs, add them to the set, with the `-` last: `'A-Za-z0-9_.-'`. These three are safe in
scripts, crontabs and addresses. Quotes, `$`, `%`, `@` and spaces have a meaning there and would need protection.

## In a script

With `set -o pipefail`, the line above counts as failed: `head` leaves early and `tr` is cut off. So read a
fixed amount, and cut the text in Bash:

```run
password=$(head -c 500 /dev/urandom | LC_ALL=C tr -dc 'A-Za-z0-9')
password=${password:0:20}
echo "${#password} characters"
```

```output
20 characters
```

About every fourth byte is a letter or a digit, so 500 bytes are plenty for 20 characters.

## Put it in a file, not on the screen

`umask 077` makes sure that nobody else can read the new file, from the first moment. The parentheses keep that
setting to this one line:

```run
(umask 077; echo "$password" > shop-db.password)
stat -c '%A %n' shop-db.password
```

```output
-rw------- shop-db.password
```

## Words that you can remember

If a person has to type it, take some random words. The list should have several thousand, such as
`/usr/share/dict/words` or one of the lists made for this, called *diceware*:

```run
shuf -n 5 --random-source=/dev/urandom words.txt | paste -sd -
```

```output
…-…-…-…-…
```

This example only has twelve words to choose from. That's too few for a real one.

## With `openssl`

Where it's installed (it isn't on this machine), this is shorter: `openssl rand -base64 18` prints 24 characters.
They may include `/` and `+`, which cause trouble in addresses and in `sed`. `openssl rand -hex 20` prints 40, only
digits and the letters a to f.

## Usual mistakes

- **`$RANDOM`, or `date | md5sum`.** Both can be guessed. They are fine for test data, not for secrets.
- **`tr: Illegal byte sequence`** on a Mac: `LC_ALL=C` is missing. It tells `tr` to look at single bytes.
- **The password as an argument**, as in `./import.sh --password SECRET`: everyone on the machine can see it in the
  list of processes. [Keep it out of the script](/howto/keep-passwords-out-of-scripts/) and out of the command line.
