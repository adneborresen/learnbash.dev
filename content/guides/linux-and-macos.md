---
title: "What is different on a Mac"
description: "The Mac's Bash is old, and its sed, date and stat take other options than on Linux. What breaks, what to write instead, and how one script runs on both."
category: Understand the shell
keywords: [bash on mac, macos vs linux commands, "bash 3.2", bsd vs gnu, "sed -i mac", "date -d mac", homebrew coreutils, portable bash script, "illegal option", "readlink -f mac", "mapfile: command not found", "declare: -A: invalid option"]
related: [guides/bash-sh-zsh, guides/open-a-terminal, guides/package-managers, guides/dates-and-times, syntax/shebang]
exercises: []
setup: |
  printf 'mode=test\nport=80\n' > shop.conf
  printf 'lamp,4\ndesk,2\n' > stock.csv
  printf 'mode=test\n' > notes.txt
---

macOS and Linux are relatives. `cd`, `ls`, `grep`, pipes, redirection, permissions: nearly all you've learned works in the
Mac's Terminal. Three things don't match, and they explain almost every "works on the server, fails on my Mac":

1. The shell in the Terminal is **zsh**, not Bash.
2. The Bash that comes with macOS is version **3.2**, from 2006.
3. The other commands come from **BSD**, not from GNU. They have the same names and partly other options.

This page's machine is a Linux, so what a Mac does is only described here. The Run buttons show the Linux side.

## The usual suspects

| On Linux | On a Mac | On both |
|---|---|---|
| `sed -i 's/a/b/' f` | `sed -i '' 's/a/b/' f` | `sed -i.bak 's/a/b/' f` |
| `date -d yesterday` | `date -v-1d` | a function, [see below](#one-script-for-both) |
| `date -d @1772442000` | `date -r 1772442000` | – |
| `stat -c %s f` (size) | `stat -f %z f` | `wc -c < f` |
| `stat -c %Y f` (changed) | `stat -f %m f` | – |
| `grep -P '\d+'` | – | `grep -E '[0-9]+'` |
| `readlink -f f` | from macOS 12.3 on | – |
| `du --max-depth=1` | – | `du -d 1` |
| `ps aux --sort=-%cpu` | `ps aux -r` | `ps aux \| sort -k 3 -rn` |
| `head -n -1 f` | – | `sed '$d' f` |
| `find -name '*.log'` | – | `find . -name '*.log'` |
| `ls shop -l` | – | `ls -l shop` |

The last two are worth getting used to anywhere: name the folder for `find`, and write options before file names.

Many long options are missing as well. A Mac's `ls`, `cp` and `mkdir` know `-a` and `-p`, but not `--all` or
`--parents`. The message is then `illegal option` or `unrecognized option`.

## The most famous one: `sed -i`

`-i` changes the file itself and can keep a copy. For the BSD version, the ending of the copy is a word of its own, and it
isn't optional. So on a Mac, `sed -i 's/test/live/' notes.txt` takes your command for the ending and the file name for
the command:

```
sed: 1: "notes.txt": extra characters at the end of n command
```

The Mac's form with `''` fails on Linux in turn, where the empty word is taken for the command:

```run
sed -i '' 's/test/live/' notes.txt
```

```output
sed: can't read s/test/live/: No such file or directory
```

With an ending directly after `-i`, both do the same:

```run
sed -i.bak 's/test/live/' shop.conf && rm shop.conf.bak
cat shop.conf
```

```output
mode=live
port=80
```

Write patterns with `-E`, too. `\+`, `\?` and `\|` without it are an extra of GNU `sed`.

## Bash 3.2

From version 4 on, Bash has another licence, the GPL 3, and Apple has stayed with the last version before it. That one has
arrays, `[[ ]]`, `=~`, `<( )`, `<<<` and `pipefail`. These came later:

| Missing in 3.2 | Write instead |
|---|---|
| `declare -A` | a `case`, or a newer Bash |
| `mapfile -t lines < f` | `lines=(); while IFS= read -r l; do lines+=("$l"); done < f` |
| `${x,,}`, `${x^^}` | `tr '[:upper:]' '[:lower:]' <<< "$x"` |
| `cmd \|& less` | `cmd 2>&1 \| less` |
| `cmd &>> log` | `cmd >> log 2>&1` |
| `wait -n` | `wait "$pid"`, one after the other |
| `${a[-1]}` | `${a[${#a[@]}-1]}` |
| `${x:0:-4}` | `${x%????}` |
| `[[ -v x ]]` | `[ -n "${x+x}" ]` |
| `printf '%(%F)T'` | `date +%F` |
| `**` with `globstar` | `find` |
| `{01..12}` gives `1 2 3 …` | `printf '%02d\n' {1..12}` |

What you see is `mapfile: command not found`, or `bad substitution` for `${x,,}`. Two differences cause more trouble than
the rest.

**`declare -A`** prints an error, and then the script goes on with a wrong result: Bash treats the
name as an ordinary list, every key becomes number 0, and the last value overwrites all others:

```sh
declare -A price
price[lamp]=30
price[desk]=99
echo "${price[lamp]}"
```

```
prices.sh: line 1: declare: -A: invalid option
declare: usage: declare [-afFirtx] [-p] [name[=value] ...]
99
```

**An empty list with `set -u`.** Before Bash 4.4, `"${files[@]}"` stops the script with `files[@]: unbound variable`
if there's nothing in it. `${files[@]+"${files[@]}"}` works in every version.

If your script needs a newer Bash, let it [say so at the start](/guides/bash-versions/#say-what-your-script-needs).
What zsh does differently is in the guide about [Bash, sh and zsh](/guides/bash-sh-zsh/#what-zsh-does-differently).

## What isn't there

| Linux | On a Mac |
|---|---|
| `/proc` | doesn't exist; ask `ps`, `lsof`, `sysctl` |
| `/home/ada` | `/Users/ada` |
| `apt`, `dnf` | [`brew`](/guides/package-managers/) |
| `systemctl`, `journalctl` | `launchctl`, `log show` |
| `ip address`, `ss -ltnp` | `ifconfig`, `lsof -nP -iTCP -sTCP:LISTEN` |
| `lsblk` | `diskutil list` |
| `free -h` | `vm_stat`, or the app Activity Monitor |
| `nproc` | `sysctl -n hw.ncpu` |
| `tac` | `tail -r` |
| `sha256sum`, `md5sum` | only from macOS 15 on; `shasum -a 256` and `md5` in every version |
| [`xdg-open`](/howto/open-a-file-from-the-terminal/), [`xclip`](/howto/copy-to-the-clipboard/) | `open`, `pbcopy` |
| `timeout`, `watch`, `flock`, `wget`, `tree` | install them, or do without |

Smaller differences that can cost you an hour:

- **Capital letters.** The disk of a Mac normally treats `Logo.png` and `logo.png` as the same file. On the Linux
  server they are two, and a page that worked on your Mac has lost its picture.
- **`cp -r photos/ backup`**, when `backup` exists. With the slash after `photos`, a Mac copies what's *in* the
  folder, Linux the folder itself. Tab adds that slash by itself. Leave it out, and both copy the folder.
- **`xargs -r`** isn't needed on a Mac, whose `xargs` does nothing anyway when there's no input. Older versions refuse the
  option.
- **`wc -l < file`** puts spaces in front of the number. Compare it as a number, not as text.
- **`.DS_Store`** is a file the Finder leaves in folders. It turns up in archives and copies.

## Get the same tools as on Linux

With [Homebrew](https://brew.sh), your Mac gets a current Bash and the GNU tools:

```sh
brew install bash coreutils gnu-sed grep findutils gawk
```

The system's own ones stay as they are, because programs of the Mac rely on them. So the GNU versions get a `g` in
front: `gdate`, `gstat`, `greadlink`, `gsed`, `ggrep`, `gfind`, `gxargs`. Programs that the Mac doesn't have at all,
such as `timeout` and `shuf`, keep their names.

If you want them without the `g` in your terminal, put their folder first in your `PATH`. This line goes into `~/.zshrc`, or
into `~/.bash_profile` if you use Bash:

```sh
PATH="$(brew --prefix)/opt/coreutils/libexec/gnubin:$PATH"
```

`gnu-sed`, `grep` and `findutils` have such a folder too. It's comfortable, but only on your own machine: a script
that relies on it fails on a colleague's Mac.

The new Bash is in `/opt/homebrew/bin/bash`, on Macs with an Intel processor in `/usr/local/bin/bash`. `/bin/bash`
remains the old one, so begin scripts with `#!/usr/bin/env bash`, which takes the first in your `PATH`. To use it in
the Terminal instead of zsh:

```sh
echo "$(brew --prefix)/bin/bash" | sudo tee -a /etc/shells
chsh -s "$(brew --prefix)/bin/bash"
```

## One script for both

Use what both have, and where that's not possible, look which version is there. Test for the tool and not for the
system: a Mac may have GNU tools. GNU programs answer to `--version`, those of BSD mostly don't:

```run
cat > report.sh <<'END'
#!/usr/bin/env bash
set -euo pipefail

if date --version > /dev/null 2>&1; then
  yesterday() { date -d yesterday +%F; }     # GNU, on Linux
else
  yesterday() { date -v-1d +%F; }            # BSD, on a Mac
fi

size=$(wc -c < stock.csv)
echo "stock of $(yesterday): $((size)) bytes"
END
bash report.sh
```

```output
stock of 20…: 14 bytes
```

Put such differences into small functions at the top, then the rest of the script needn't know about them.
(`$((size))` removes the spaces that a Mac's `wc` puts in front of the number.)

Then test it on both. Without a Mac, a container at least shows whether the old Bash understands your script. This one has
Bash 3.2, and gets the GNU tools first:

```sh
docker run --rm -v "$PWD:/work" -w /work bash:3.2 \
  sh -c 'apk add -q coreutils && bash report.sh'
```

GitHub Actions has machines with macOS: `runs-on: macos-latest`. See
[scripts in containers and CI](/guides/scripts-in-containers-and-ci/).

## Is it worth it?

- **The script only runs on servers.** Write it for Linux, and test it there or in a container. Nobody needs it on a Mac.
- **A team with Macs and Linux uses it.** Stay with the third column of the first table and Bash 3.2, or ask everybody to
  `brew install bash coreutils`, and check for it at the start.
- **It grows more and more special cases.** Then [Python](/guides/bash-or-python/) is less work: its libraries behave
  the same on both.
