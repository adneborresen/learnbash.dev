---
title: Modern command-line tools
description: "ripgrep, fd, bat, fzf, zoxide, ncdu and other newer programs beside grep, find and cat: what they do better, their names on Ubuntu, and what surprises people."
category: Start here
keywords: [ripgrep, fzf, fd-find, batcat, zoxide, ncdu, eza, "rust command line tools", "alternative to grep", "best linux command line tools", htop, tldr]
related: [guides/which-text-tool, commands/grep, commands/find, commands/du, howto/find-files-with-a-text, guides/dotfiles, guides/package-managers, howto/read-a-yaml-file]
exercises: []
---

| Classic | Newer | What it does better | Package on Ubuntu | Command on Ubuntu |
|---|---|---|---|---|
| `grep -r` | ripgrep | Searches a whole project without further options, and is faster if the project is large | `ripgrep` | `rg` |
| `find` | fd | `fd lamp` instead of `find . -name '*lamp*'` | `fd-find` | **`fdfind`** |
| `cat`, `less` | bat | Colours, line numbers, marks what has changed in Git | `bat` | **`batcat`** |
| Ctrl+R | fzf | Shows all matching commands of your history as you type | `fzf` | `fzf` |
| `cd` | zoxide | Jumps to a folder with a part of its name | `zoxide` | `z` |
| `du` | ncdu | Shows what fills the disk, to walk through with the arrow keys | `ncdu` | `ncdu` |
| `df` | duf | The disks as a readable table | `duf` | `duf` |
| `ls`, `tree` | eza | Colours, Git status, folders as a tree | `eza` | `eza` |
| `top` | htop, btop | Scroll, search and end processes with keys; btop also draws curves | `htop`, `btop` | `htop`, `btop` |
| `man` | tldr | A few examples for each command instead of the whole manual | `tealdeer` | `tldr` |
| `git diff` | delta | Shows changes in colour, down to the changed word | `git-delta` | `delta` |
| `time` | hyperfine | Runs a command many times and compares the averages | `hyperfine` | `hyperfine` |
| `grep` in YAML | yq | Reads YAML files as they are meant. There are [two programs with this name](/howto/read-a-yaml-file/) | `yq` | `yq` |

All of them are in the package lists of Ubuntu 24.04 and 26.04. None is on this site's practice machine. We ran the examples on this
page on both versions of Ubuntu.

## Who are they for?

They're made for people who work in a terminal every day. Begin with `rg` and `fzf`. You don't need the whole table.

- **Learn [`grep`](/commands/grep/) and [`find`](/commands/find/) first.** They're on nearly every server, in nearly every container and
  in most answers that you'll find on the internet. The newer ones are easy to pick up afterwards.
- **Write scripts with the classic ones.** On another machine, `rg` is missing, or `fd` has another name.
- **On a server that isn't yours**, ask before you install something for your own comfort.

## Install them

```sh
sudo apt install ripgrep fd-find bat fzf zoxide ncdu
```

On other systems, according to the documentation of the programs (we haven't tried these):

| System | Command | Names |
|---|---|---|
| Fedora | `sudo dnf install ripgrep fd-find bat fzf zoxide ncdu` | `fd`, `bat` |
| Alpine | `apk add ripgrep fd bat fzf zoxide ncdu`, as root | `fd`, `bat` |
| Mac with [Homebrew](https://brew.sh) | `brew install ripgrep fd bat fzf zoxide ncdu` | `fd`, `bat` |

For [Ctrl+R with `fzf`](#choose-from-a-list-fzf), the line is another one there: `eval "$(fzf --bash)"`. A Mac starts zsh and not Bash, unless you've changed that: write
`source <(fzf --zsh)` and `eval "$(zoxide init zsh)"` into `~/.zshrc`.

## Search in files: rg

`rg` needs only the word. It searches the folder that you're in and everything below it:

```
$ rg TAX
docs/setup.md
3:TAX is set in src/invoice.sh.

src/report.sh
3:echo "Orders without TAX:"

src/invoice.sh
4:TAX=0.19
6:awk -v p="$price" -v t="$TAX" 'BEGIN { printf "%.2f\n", p * (1 + t) }'
```

`grep -rn TAX .` finds three lines more in the same project:

```
./.env:2:TAX=0.19
./debug.log:1:12:01 TAX missing
./build/invoice.out:1:TAX=0.19 copied
```

**This surprises everybody once: `rg` leaves files out and doesn't say so.** It skips hidden files, whose names begin with a dot,
binary files such as pictures, and in a Git project everything that `.gitignore` names. Most of the time that's what you want. If
something should be there and isn't found, ask again:

| Command | What it searches |
|---|---|
| `rg --hidden TAX` | hidden files too, here `.env` |
| `rg -uu TAX` | hidden files, and what `.gitignore` names |
| `rg -uuu TAX` | everything, binary files too, like `grep -r` |

Often used: `-i` ignores upper and lower case, `-l` prints only the names of the files, `-t sh` searches only shell files, and
`-g '*.csv'` only files with such a name. With `-g '*.log'`, it also searches those that `.gitignore` names.

## Find files by name: fd

```
$ fdfind lamp
photos/2026/desk lamp.jpg
photos/2026/lamp.jpg
$ fdfind -e sh
src/invoice.sh
src/report.sh
```

A part of the name is enough. `-e` looks for the ending. `fd` skips the same files as `rg`: `-H` adds the hidden ones, `-I` those in
`.gitignore`.

```
$ fdfind out
$ fdfind -I out
build/invoice.out
```

The pattern is a [regular expression](/guides/regular-expressions/), not a wildcard. `fdfind '*.sh'` therefore ends with
`repetition operator missing expression`. Write `-e sh`, or `-g '*.sh'` for wildcards.

### Short names on Ubuntu and Debian

Other programs had the names `fd` and `bat` already, so the packages install `fdfind` and `batcat`. Two lines in the file
[`~/.bashrc`](/guides/startup-files/) give you the short ones. Open it with `nano ~/.bashrc`, and add them at the end:

```sh
alias fd=fdfind
alias bat=batcat
```

Open a new terminal, and they work. Aliases [don't work in scripts](/commands/alias/).

## Choose from a list: fzf

`fzf` takes lines, lets you type a few letters, and prints the line that you choose. It's most useful for the history of your
commands. For that, add this line at the end of `~/.bashrc`, and open a new terminal:

```sh
source /usr/share/doc/fzf/examples/key-bindings.bash
```

It works on Ubuntu 24.04 and 26.04, but not in their Docker images, which leave out most of `/usr/share/doc`. Many instructions show
`eval "$(fzf --bash)"` instead. That needs a newer `fzf`: on 26.04 it's fine, on 24.04 it says `unknown option: --bash`.

Now press **Ctrl+R** and type a part of an old command:

```
  2       sudo systemctl restart nginx
> 4       sudo journalctl -u nginx --since today
  2/7 +S ──────────────────────────────────────────
> nginx
```

The arrow keys choose, Enter puts the command on your line, and there you can change it before you press Enter again. Escape leaves
the list.

**Ctrl+T** does the same with files: type `batcat`, a space, press Ctrl+T, and choose. The name is added to the line, with
backslashes before the spaces if it needs them. **Alt+C** goes into the folder that you choose.

It also works in the middle of a command, with any list:

```sh
nano "$(rg -l TAX | fzf)"
```

## Read a file: bat

```
$ batcat src/report.sh
───────┬──────────────────────────────────
       │ File: src/report.sh
───────┼──────────────────────────────────
   1   │ #!/usr/bin/env bash
   2   │ set -euo pipefail
   3   │ echo "Orders without TAX:"
   4   │ wc -l < orders.csv
───────┴──────────────────────────────────
```

On the screen, it's in colour. Long files open as in [`less`](/commands/less/): leave with `q`. To copy text out of it, use
`batcat -p`, which leaves out the frame and the numbers. In a pipe or a redirection it does that by itself, and behaves like `cat`.
`batcat -A` makes tabs, line ends and other invisible characters visible.

## What fills the disk: ncdu

`ncdu` counts everything in the folder that you're in, hidden files too, then shows the largest first:

```
--- /home/ada/shop -----------------------------------------
    1.2 MiB [##########] /.git
    1.0 MiB [########  ] /photos
   12.0 KiB [          ] /src
    8.0 KiB [          ] /docs
…
```

Enter goes into a folder, the left arrow back out, `q` leaves. **`d` deletes** the marked file or folder with everything in it. It
asks first, but nothing brings the files back afterwards. `ncdu -r` starts it without this key. For the whole system:
`sudo ncdu -x /`, which stays on one disk.

## Jump to a folder: zoxide

Add `eval "$(zoxide init bash)"` at the end of `~/.bashrc`. From then on, zoxide remembers where you've been, and `z` takes you back:

```
$ z 2026
$ pwd
/home/ada/shop/photos/2026
$ z shop src
$ pwd
/home/ada/shop/src
```

It knows only folders that you've visited since you added the line. For all others it says `zoxide: no match found`. Then give the path
as for `cd`: `z ~/shop/docs`. If several folders match, it takes the one that you've used most often and most recently.

## Usual mistakes

- **`fd: command not found`**, although it's installed. On Ubuntu, it's [called `fdfind`](#short-names-on-ubuntu-and-debian).
- **`apt install fd`** says `Unable to locate package fd`, and `apt install delta` installs another program with that name. The
  packages are called `fd-find` and `git-delta`.
- **`rg` finds nothing, and `grep -r` does.** The file is hidden or in `.gitignore`. Try `rg -uuu`.
- **A `while read` loop with `rg` in it stops after the first round.** Without a folder, `rg` reads from its input when that isn't the
  keyboard, and so it eats the rest of the list. Give it a folder: `rg -l TAX .`
- **`tldr tar` says `Page cache not found`.** Type `tldr --update` once. It downloads the pages. On Ubuntu 24.04 this ends with
  `Could not update cache`, because the program asks for an address that's gone. Fetch the pages yourself (needs the package `unzip`):

  ```sh
  mkdir -p ~/.cache/tealdeer
  wget https://github.com/tldr-pages/tldr/releases/latest/download/tldr.zip
  unzip -q tldr.zip 'pages/*' -d ~/.cache/tealdeer/tldr-pages
  ```

- **`alias cat=batcat`, `alias grep=rg`.** Then your fingers learn commands that don't exist elsewhere, and options that mean something
  else: `rg -r` replaces text, `rg -h` shows the help. Keep the names apart.
