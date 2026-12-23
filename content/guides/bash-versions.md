---
title: "Bash versions: what came when, and which one you have"
description: "Which Bash is on Ubuntu, Debian, Red Hat and a Mac, which version brought which feature, what newer ones do differently, and how a script asks."
category: Write better scripts
keywords: [bash version, which bash version, BASH_VERSINFO, BASH_VERSION, bash 5.3, bash 5.2, bash 4 features, bash 3.2 macos, upgrade bash, bash changelog, new in bash, version check, shellshock, "CVE-2014-6271"]
related: [guides/bash-sh-zsh, guides/linux-and-macos, syntax/shebang, howto/compare-versions, howto/which-linux-is-this, guides/scripts-in-containers-and-ci]
---

A script that runs on your computer can fail on a server, only because the Bash there is older. This page
says what to expect where. What came with which version was tried with each of them.

## Which one do I have?

```run
echo "$BASH_VERSION"
```

```output
5.2.37(1)-release
```

This is the Bash that reads the line, so it's also right inside a script. `bash --version` starts another one, the
first in your `PATH`, and that may be a different one on a Mac.

## Which system has which?

| System | Bash |
|---|---|
| Ubuntu 20.04, 22.04, 24.04, 26.04 | 5.0, 5.1, 5.2, 5.3 |
| Debian 11, 12, 13 | 5.1, 5.2, 5.2 |
| Red Hat, Rocky and AlmaLinux 8, 9, 10 | 4.4, 5.1, 5.2 |
| Amazon Linux 2, 2023 | 4.2, 5.2 |
| openSUSE Leap 15.6, 16.0 | 4.4, 5.2 |
| CentOS 7 | 4.2 |
| Fedora and Arch | the newest |
| macOS, all versions | 3.2, from 2006 |
| Alpine | none, until you install it |

An update of the system repairs mistakes in its Bash, but stays with the version. A newer one comes with the next
version of the system.

## What came with which version

A script for all the servers in the table needs what 4.2 has. If the oldest ones don't matter to you, take 5.1.

| Version | New |
|---|---|
| 4.0 (2009) | [`declare -A`](/syntax/associative-arrays/), [`mapfile`](/commands/mapfile/), `${v^^}` and `${v,,}`, `**` with [`globstar`](/syntax/shopt/), `&>>`, `\|&`, `;&` in [`case`](/syntax/case/), `{01..12}` and `{0..60..5}`, `read -t 0.5`, `coproc` |
| 4.1 (2009) | `exec {fd}> file`, `read -N`, `BASH_XTRACEFD` |
| 4.2 (2011) | `[[ -v name ]]`, `${v:0:-4}`, `${a[-1]}`, `printf '%(%F)T'`, `declare -g`, `lastpipe` |
| 4.3 (2014) | `declare -n`, `wait -n`, `a[-1]=…`, `[[ -v price[lamp] ]]` |
| 4.4 (2016) | `${v@Q}`, `mapfile -d ''`, `local -`, `inherit_errexit`, empty lists with `set -u` |
| 5.0 (2019) | `$EPOCHSECONDS`, `$EPOCHREALTIME`, `wait -f` |
| 5.1 (2020) | `$SRANDOM`, `wait -n -p name`, `${v@U}`, `price=(lamp 30 desk 80)` for `declare -A` |
| 5.2 (2022) | `${price[@]@k}`, `&` in replacements, `.*` without `.` and `..` |
| 5.3 (2025) | `${ command; }`, `GLOBSORT`, `read -E`, `source -p`, clearer error messages |

Lists, `[[ ]]`, `=~`, `<( )`, `<<<`, `printf -v`, `PIPESTATUS` and `pipefail` are older than that: they work
everywhere, also on a Mac. How to do without the others is in the guide about
[Linux and macOS](/guides/linux-and-macos/#bash-3-2).

## Where a newer version does something else

Old scripts nearly always go on working. There are a few exceptions. The one you'll most likely meet is `&` in the new text of a
replacement. Since 5.2, it stands for what was found. In quotes it's a plain `&` again:

```run
text="salt and pepper"
echo "${text/and/&}"
echo "${text/and/"&"}"
```

```output
salt and pepper
salt & pepper
```

Before 5.2, both lines print `salt & pepper`. The Bash of a Mac keeps the inner quotes: `salt "&" pepper`. If your script
runs there too, write `shopt -u patsub_replacement 2> /dev/null` at the top and leave the inner quotes out.

The others:

- **`.*`**, since 5.2. It used to stand for `.` and `..` too, so `du -s .*` counted the folder above as well.
- **An empty list with `set -u`**, since 4.4. Before, `"${files[@]}"` stopped the script with `unbound variable`.
- **`cd ""`**, since 5.3. An empty name, usually from an empty variable, is now an error. Before, `cd` stayed where it was and
  reported success. `cd "${dir:?}"` stops in every version.
- **The words of some error messages**, in 5.2 and 5.3. A script that looks for a certain text in them breaks. Look at the
  [exit status](/syntax/exit-status/) instead.

## Shellshock: an old hole

In 2014, people found out that Bash ran commands hidden in a variable, and so many web servers ran the commands of strangers. This is the test:

```run
env x='() { :;}; echo vulnerable' bash -c 'echo test'
```

```output
test
```

If `vulnerable` appears as well, this Bash is older than the correction from that year. Then the whole system needs a new version, not only Bash.

## Say what your script needs

Without a check, an old Bash runs a new script up to the line that it doesn't understand, and stops halfway or,
worse, goes on. `BASH_VERSINFO` has the parts of the version as numbers:

```run
cat > stock.sh <<'END'
#!/usr/bin/env bash
if (( BASH_VERSINFO[0] * 100 + BASH_VERSINFO[1] < 403 )); then
  echo "stock.sh needs Bash 4.3 or later. This is $BASH_VERSION." >&2
  exit 1
fi
echo "Counting the stock"
END
bash stock.sh
```

```output
Counting the stock
```

`403` is 4.3. On a Mac, this prints `stock.sh needs Bash 4.3 or later. This is 3.2.57(1)-release.` Put it at the
very top. Bash reads a script command by command, so it doesn't matter that it wouldn't understand the lines below.

## Try your script with another version

With Docker, any version is one line away:

```sh
docker run --rm -v "$PWD":/work -w /work bash:3.2 bash stock.sh
docker run --rm -it bash:5.3
```

The first line runs `stock.sh` from this folder with Bash 3.2, the second gives you a prompt with 5.3. Only Bash itself
is of that age: the other commands come from a current Alpine Linux, not from a Mac or an old server.

## A newer Bash on a Mac

`brew install bash` puts it next to the old one, which stays `/bin/bash`. A script that begins with `#!/bin/bash` still
gets 3.2. `#!/usr/bin/env bash` takes the first in the `PATH`, which is the new one.

## Usual mistakes

- **Comparing the version as text.** For `[[ $BASH_VERSION > 4.3 ]]`, version 10 will be older than 4.3, because `1`
  comes before `4`. Compare the numbers in `BASH_VERSINFO`, as above.
- **A test with the wrong Bash.** `bash script.sh` ignores the first line of the script. On a Mac that can be the new
  Bash, while `./script.sh` with `#!/bin/bash` still gets the old one.
- **Replacing the Bash of a server** to get one feature. The system's own scripts count on it. Write the line in an older
  way, or run the script in a [container](/guides/scripts-in-containers-and-ci/).
- **Blaming Bash for `grep`, `sed` or `date`.** Those are programs of their own, with versions of their own.
