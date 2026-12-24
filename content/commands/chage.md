---
title: chage
description: Shows and changes when a user must choose a new password and when an account closes.
category: Permissions and users
keywords: [password expiry, force password change, expire account, password aging, temporary account, "must change password at next login", account end date]
usage: chage [OPTION]... USER
options:
  - flags: ["-l", "--list"]
    text: Show the dates and rules for this user's password and account.
  - flags: ["-d", "--lastday"]
    arg: DATE
    text: Set the date of the last password change. 0 makes the user choose a new one at the next login.
  - flags: ["-E", "--expiredate"]
    arg: DATE
    text: Close the account on this day. -1 removes the date.
  - flags: ["-M", "--maxdays"]
    arg: DAYS
    text: Require a new password after this many days. -1 removes the rule.
  - flags: ["-m", "--mindays"]
    arg: DAYS
    text: Only allow the next password change after this many days.
  - flags: ["-W", "--warndays"]
    arg: DAYS
    text: Warn the user this many days before the password expires.
  - flags: ["-I", "--inactive"]
    arg: DAYS
    text: Lock the account this many days after its password has expired.
  - flags: ["-i", "--iso8601"]
    text: Print dates as year-month-day.
related: [commands/passwd, commands/usermod, commands/useradd, commands/sudo]
exercises: []
setup: |
  allow_sudo
  for user in ada ben; do
    useradd -m -s /bin/bash "$user"
    echo "$user:Kiln-Otter-42" | chpasswd
    chage -d 2025-03-02 -m 0 -M 99999 -W 7 "$user"
  done
---

## Make somebody choose a new password

After you've given Ada a temporary password, this makes her replace it at her next login:

```run
sudo chage -d 0 ada
```

It sets the date of the last change to "never". `passwd -e ada` does the same. The effect is visible in the list:

```run
sudo chage -l ada | head -n 2
```

```output
Last password change					: password must be changed
Password expires					: password must be changed
```

## Look at the rules

```run
sudo chage -l ben
```

```output
Last password change					: Mar 02, 2025
Password expires					: never
Password inactive					: never
Account expires						: never
Minimum number of days between password change		: 0
Maximum number of days between password change		: 99999
Number of days of warning before password expires	: 7
```

This is what most systems start with: a password never expires. 99999 days are more than 270 years.

You can look at your own dates without `sudo`: `chage -l "$USER"`. Changing them takes root.

## Close an account on a certain day

For somebody who only helps out until the end of January. The account works for the last time on the day before the date:

```run
sudo chage -E 2030-02-01 ben
sudo chage -l ben | grep Account
```

```output
Account expires						: Feb 01, 2030
```

This is stronger than locking the password with `passwd -l`, because it also refuses logins with an SSH key. The user's files
stay where they are. `-1` removes the date again:

```run
sudo chage -E -1 ben
```

To close an account at once, use a date in the past: `sudo chage -E 2000-01-01 ben`. Sessions that are already open aren't ended.

## Require a new password regularly

Here every 90 days, with a warning two weeks before:

```run
sudo chage -M 90 -W 14 ben
sudo chage -l ben | grep expires
```

```output
Password expires					: May 31, 2025
Account expires						: never
Number of days of warning before password expires	: 14
```

The days count from the last change, and Ben's was in March 2025. So his password has already expired, and he has to choose a new
one at his next login. To give him the 90 days, start counting today: `sudo chage -d "$(date +%F)" ben`.

Ask first whether you need the rule. The American standards agency NIST, among others, now advises against it: people who must
change their password all the time pick weak ones. A change makes sense when a password may be known to others.

The rule for *new* accounts is `PASS_MAX_DAYS` in `/etc/login.defs`. It doesn't change accounts that exist already.

## All users in one list

```run
for user in ada ben; do
  printf '%s: ' "$user"
  sudo chage -i -l "$user" | sed -n '2s/.*: //p'
done
```

```output
ada: password must be changed
ben: 2025-05-31
```

`-i` prints dates that can be sorted. To go through all people instead of these two, take the names from
`awk -F: '$3 >= 1000 && $3 < 60000 { print $1 }' /etc/passwd`.

## Usual mistakes

- **`-E` or `-M`?** `-E` closes the account. `-M` only makes the user choose a new password.
- **A rule for a user that runs cron jobs or services.** When the password has expired, its cron jobs may stop as well. Such users
  need no password: lock it with `passwd -l`, and set no `-M`.
- **SSH keys and `-d 0`.** Somebody who logs in with a key is also asked for a new password, and first for the old one. If they
  never had one, they can't get in.
- **A date in another form.** `1.2.2030` is refused with `chage: invalid date`, but `01/02/2030` is accepted and means 2 January.
  Always write `2030-02-01`, and check the result with `-l`: a month 13 isn't refused either.
- **Without an option**, `chage ben` asks for each value. Enter keeps what is in the brackets.
