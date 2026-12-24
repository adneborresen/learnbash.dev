---
title: "Keep your settings: dotfiles"
description: "Which settings files are worth keeping, a ~/.bashrc you can still read, one folder with a safe install script, Git without secrets, and a way back in."
category: Understand the shell
keywords: [dotfiles, backup bashrc, sync settings between computers, dotfiles git repository, symlink dotfiles, install script, bashrc example, move settings to new computer, broken bashrc, terminal closes immediately, bash --norc, gitconfig]
related: [guides/startup-files, commands/ln, commands/bind, howto/shortcuts-for-ssh, commands/git, guides/modern-tools]
exercises: [a-shorter-name, desk-setup, a-shortcut, safe-to-repeat]
setup: |
  host_names web01
  mkdir -p -m 700 .ssh
  ssh-keygen -q -t ed25519 -N '' -C ada@laptop -f .ssh/id_ed25519
  cat > .ssh/config <<'XSETUPX'
  Host web01
    User ada
  XSETUPX
  cat > .inputrc <<'XSETUPX'
  $include /etc/inputrc
  set completion-ignore-case on
  XSETUPX
  printf 'syntax on\nset number\n' > .vimrc
  cat > .gitconfig <<'XSETUPX'
  [user]
    name = Ada
    email = ada@shop.example
  [github]
    token = lamp-1971
  XSETUPX
  echo 'ls' > .bash_history
  # The server: another account on this machine
  useradd -m -s /bin/bash ada
  echo "ada:$RANDOM$RANDOM" | chpasswd
  cp .bashrc .bash_profile /home/ada/
  mkdir -m 700 /home/ada/.ssh
  cp .ssh/id_ed25519.pub /home/ada/.ssh/authorized_keys
  chown -R ada:ada /home/ada
  start_ssh_server
  sleep 1
  sed 's/^/web01 /' /etc/dropbear/dropbear_ed25519_host_key.pub > .ssh/known_hosts
---

Your aliases, the colours of your editor, the keys you've changed: all of that is in small text files in your home folder.
Their names start with a dot, so `ls` doesn't show them, and people call them dotfiles. On a new computer or a server, they're
missing. This guide puts them into one folder that you can take along.

```run
ls -A ~
```

```output
.bash_history  .bash_profile  .bashrc  .gitconfig  .inputrc  .ssh  .vimrc
```

## Which ones are worth keeping?

Those you've written yourself and would miss:

| File | Settings for |
|---|---|
| `~/.bashrc` | [Bash](/guides/startup-files/): aliases, functions, history, the [prompt](/prompt/) |
| `~/.inputrc` | [the keys at the prompt](/commands/bind/), and what Tab does |
| `~/.vimrc` | [Vim](/guides/vim-basics/) |
| `~/.gitconfig` | [Git](/commands/git/): your name, the editor, short commands |
| `~/.ssh/config` | [short names for servers](/howto/shortcuts-for-ssh/) |

Others are in `~/.config`, in a folder for each program.

Leave these where they are:

- **Keys and passwords**: `~/.ssh/id_ed25519`, `~/.netrc`, `~/.aws/credentials`. A new computer gets
  [a key of its own](/guides/ssh-keys/).
- **What programs write by themselves**: `~/.bash_history`, `~/.viminfo`, `~/.cache`. The history is full of file names and
  addresses, and sometimes there's a password in it.

## One folder

Copy them into a folder, and leave out the dot, so that you can see them there:

```run
mkdir ~/dotfiles
cd ~/dotfiles
cp ~/.inputrc inputrc
cp ~/.vimrc vimrc
cp ~/.gitconfig gitconfig
cp ~/.ssh/config ssh-config
ls
```

```output
gitconfig  inputrc  ssh-config  vimrc
```

## A `~/.bashrc` you can still read

This file is an exception. The one you have came with your system and fits it, and installers like to add lines at its end. So
let it stay, and write your own settings into a second file, which it reads:

```run
cat > bashrc <<'END'
# My settings for Bash. ~/.bashrc reads this file.

# Nobody is typing? Then stop here.
[[ $- == *i* ]] || return

# Remember more commands, and those of all windows.
HISTSIZE=10000
HISTFILESIZE=20000
HISTCONTROL=ignoreboth
shopt -s histappend

# My own commands are in ~/bin.
case ":$PATH:" in
  *":$HOME/bin:"*) ;;
  *) PATH="$HOME/bin:$PATH" ;;
esac

export EDITOR=nano

# Create a folder and go there.
mkcd() { mkdir -p -- "$1" && cd -- "$1" || return; }

# Copy a file before I change it: shop.conf.2026-03-01
bak() { cp -ai -- "$1" "$1.$(date +%F)"; }

. ~/dotfiles/aliases

# What is only for this computer.
if [ -f ~/.bashrc.local ]; then . ~/.bashrc.local; fi
END
```

The aliases it asks for:

```run
cat > aliases <<'END'
alias ll='ls -lh'
alias la='ls -lhA'
alias ..='cd ..'
alias gs='git status -s'
END
```

Why each part is there:

- **`[[ $- == *i* ]] || return`**: `scp`, `rsync` and `ssh web01 uptime` start a Bash on the server too, and on most systems it
  reads this file. Nothing below is meant for them. `$-` contains an `i` only when somebody is typing.
- **`HISTSIZE`, `HISTFILESIZE`**: how many commands an open shell and the file remember. Without them, it's 500.
- **`HISTCONTROL=ignoreboth`** leaves out a command you repeat at once, and lines that start with a space.
- **`histappend`**: a window that closes always adds its commands to the file. Without it, a window with more than `HISTSIZE`
  commands replaces the whole file, and what the others wrote is gone.
- **`case ":$PATH:"`**: the file is read again when you type `. ~/.bashrc` or start `bash` in `bash`. Without the question, `PATH`
  would get longer each time.
- **`EDITOR`**: the program that `git commit` or `crontab -e` opens when you have to write something.
- **`mkcd` and `bak`** are [functions](/syntax/functions/), because they need `$1` in the middle. An
  [alias](/commands/alias/) only puts a longer text in the place of the first word.
- **Aliases in a file of their own**: that's the list you'll change most often, and zsh can read it too.
- **`~/.bashrc.local`** comes last, so it can change everything above it. It stays on this computer.

On Ubuntu and Debian, `~/.bashrc` sets `HISTSIZE=1000` and `HISTFILESIZE=2000`. Delete those two lines there. Bash shortens the
history file as soon as it reads such a number, before your own file comes with a larger one.

Add a line when you've missed it, with a comment that says why. Don't write `alias rm='rm -i'`. You'd get used to being asked,
and on a server without this alias nobody asks.

## An install script

The programs look for their files in the home folder, not in `~/dotfiles`. [Symbolic links](/commands/ln/) connect the two: then
`~/.vimrc` and `~/dotfiles/vimrc` are the same file, whichever you edit. This script creates them:

```run
cat > install.sh <<'END'
#!/bin/bash
# Connects the files in ~/dotfiles with the home folder.
# Can run again at any time. A file that is in the way gets a new name.
set -euo pipefail

link() {
  local file=$1 name=$2
  if [[ ! -e $file || $(readlink -- "$name") == "$file" ]]; then
    return
  fi
  if [[ -e $name || -L $name ]]; then
    mv -v -- "$name" "$name.$(date +%F-%H%M%S)"
  fi
  ln -sv -- "$file" "$name"
}

# ssh refuses a config that others can write to
chmod go-w ~/dotfiles/*
mkdir -p ~/.ssh
chmod 700 ~/.ssh

link ~/dotfiles/inputrc    ~/.inputrc
link ~/dotfiles/vimrc      ~/.vimrc
link ~/dotfiles/gitconfig  ~/.gitconfig
link ~/dotfiles/ssh-config ~/.ssh/config

line='. ~/dotfiles/bashrc'
grep -qsxF -- "$line" ~/.bashrc || echo "$line" >> ~/.bashrc
END
bash install.sh
```

```output
renamed '/home/learner/.inputrc' -> '/home/learner/.inputrc.…'
'/home/learner/.inputrc' -> '/home/learner/dotfiles/inputrc'
...
```

What makes it safe to run twice:

- `link` first asks where an existing link leads. If it's right, there's nothing to do. A file that isn't in the folder is
  skipped.
- Nothing is overwritten. What was there before gets the date and the time at the end of its name.
- `grep` looks for the line before `echo` [adds it to `~/.bashrc`](/howto/add-a-line-once/).

So the second run prints nothing and changes nothing:

```run
bash install.sh
ls -l ~/.vimrc
tail -n 1 ~/.bashrc
```

```output
lrwxrwxrwx 1 learner learner 28 … /home/learner/.vimrc -> /home/learner/dotfiles/vimrc
. ~/dotfiles/bashrc
```

Now read the settings, twice, to see that `PATH` stays short:

```run
. ~/.bashrc
. ~/.bashrc
echo "$PATH"
mkcd ~/orders/2026
pwd
```

```output
/home/learner/bin:/usr/local/sbin:/usr/local/bin:/usr/sbin:/usr/bin:/sbin:/bin
/home/learner/orders/2026
```

When everything works, delete the old files with a date in their names. `ls -d ~/.*.20* ~/.ssh/*.20*` lists them.

There are programs for this job, such as GNU Stow and chezmoi. For five files, these few lines of Bash are enough.

## Into Git, without secrets

With [Git](/commands/git/), you can see what you changed and when, and get the folder onto other computers. Before the first
commit, look for what mustn't be in it:

```run
cd ~/dotfiles
grep -rniE 'passw|token|secret|api.?key|private key' .
```

```output
./gitconfig:5:  token = lamp-1971
```

This belongs in a file outside the folder. Git can read a second one, with `include`. Move the lines in your editor, or like
this:

```run
grep -A 1 github gitconfig > ~/.gitconfig.local
chmod 600 ~/.gitconfig.local
sed -i '/github/,+1d' gitconfig
cat >> gitconfig <<'END'
[include]
  path = ~/.gitconfig.local
END
cat gitconfig
```

```output
[user]
  name = Ada
  email = ada@shop.example
[include]
  path = ~/.gitconfig.local
```

If the second file is missing on another computer, Git ignores the line without a message.

`git` isn't on this practice machine. On yours, continue like this:

```sh
git init -b main
git add .
git status
```

```
On branch main

No commits yet

Changes to be committed:
  (use "git rm --cached <file>..." to unstage)
	new file:   aliases
	new file:   bashrc
	new file:   gitconfig
	new file:   inputrc
	new file:   install.sh
	new file:   ssh-config
	new file:   vimrc
```

Read this list. Each file in it will be on every computer that gets a copy. Then create an empty, private repository at GitHub or
wherever you like, and send it there:

```sh
git commit -m "My settings"
git remote add origin git@github.com:ada/dotfiles.git
git push -u origin main
```

- **Private isn't secret.** Passwords don't belong in a private repository either.
- **If a password did get in**, deleting the line isn't enough: the old version stays in the history. Change the password.
- **Many people publish their dotfiles**, and theirs are a good place for ideas. If you do, leave out `ssh-config`. It tells
  everybody the names of your servers and your user names.

## On another computer, on a server

On a computer of your own, first create [a key](/guides/ssh-keys/) and add it to your account at GitHub, so that it may read
the private repository. Then:

```sh
git clone git@github.com:ada/dotfiles.git ~/dotfiles
bash ~/dotfiles/install.sh
```

What isn't in the repository, you create there by hand: `~/.bashrc.local` and `~/.gitconfig.local`, if you need them. Later,
`git pull` gets the changes. The links are there already, so run the script again only when it has a new line.

A server needs less: no `git`, no key for your repository, and no list of your other servers. Send it the folder from your
computer:

```run
rsync -a --exclude=.git --exclude=ssh-config ~/dotfiles web01:
ssh web01 bash dotfiles/install.sh
```

```output
'/home/ada/.inputrc' -> '/home/ada/dotfiles/inputrc'
'/home/ada/.vimrc' -> '/home/ada/dotfiles/vimrc'
'/home/ada/.gitconfig' -> '/home/ada/dotfiles/gitconfig'
```

On this page, the server is another account on the practice machine.

Do this only in your own account. Others work with `root` or `deploy` too, and they'd be surprised by your aliases. There,
you have to do without them.

## A mistake has locked you out

With one wrong line in `~/.bashrc`, every new window closes at once. `exit` does that, and so does `set -e`, at the first command
that fails. So after each change, keep the old window open and test the file in a second shell. `-i` lets Bash read
`~/.bashrc` as in a new window, `-c` gives it a command to run:

```run
echo 'exit' >> ~/dotfiles/bashrc
bash -n ~/dotfiles/bashrc
bash -i -c 'echo "it works"'
```

`it works` is missing. `bash -n` hasn't complained, because it only finds syntax errors, and `exit` isn't one. `--norc` starts Bash
without reading `~/.bashrc`:

```run
bash --norc -i -c 'echo "it works"'
sed -i '$d' ~/dotfiles/bashrc
bash -i -c 'echo "it works"'
```

```output
it works
it works
```

If you've noticed it too late:

| Where | How to get in |
|---|---|
| A window is still open | Repair the file there. |
| The new window hangs | Ctrl+C often stops the file and gives you a prompt. |
| At your own computer | Let the terminal start `bash --norc`: there's a field for the command in its settings. Or rename `.bashrc` in the file manager; in many of them, Ctrl+H shows hidden files. |
| On a server | `ssh -t web01 'bash --norc'` |

`-t` gives the new shell a terminal. With a command behind the server's name, `~/.bash_profile` isn't read. On most systems,
`~/.bashrc` still is, but only up to the line that stops when nobody is typing. That's one more reason to have that line, and
nothing above it. Ubuntu and Debian have one at the top of `~/.bashrc`, Fedora doesn't.

If that doesn't help either, you need somebody with `sudo` on that server, or the console on your provider's website.

Once you're in, `mv ~/.bashrc ~/.bashrc.broken` gives you a normal shell again, and time to look for the mistake.

## Usual mistakes

- **A link has become a file again.** `sed -i` and some editors write a new file and put it in the place of the link. Better edit
  the file in `~/dotfiles`. `ls -l ~/.vimrc` shows what you have. If it isn't a link, bring your change back with
  `cp ~/.vimrc ~/dotfiles/vimrc`, then let `install.sh` make the link again.
- **Nothing has changed after `git pull`.** The shell that is open has read the old version. Type `. ~/.bashrc`.
- **Nothing is read over SSH.** Then `~/.bash_profile` doesn't read `~/.bashrc`. See [startup files](/guides/startup-files/).
- **It's a Mac.** The shell in its Terminal is zsh, which reads `~/.zshrc`. Write `. ~/dotfiles/aliases` in there.
- **Four hundred lines from somebody else.** Take over single lines that you understand. You'll have to repair the file one day,
  perhaps on a server with `vi`.
