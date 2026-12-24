---
title: How do I run my script from anywhere?
description: Make a script a command of your own that works in every folder, by putting it into ~/bin and that folder into the PATH.
category: Inside a script
keywords: [add script to path, make script a command, custom command, run script without path, run without ./, "~/bin", "~/.local/bin", /usr/local/bin, global script]
related: [guides/where-commands-come-from, errors/command-not-found, howto/folder-of-the-script, commands/chmod, howto/set-a-variable-for-good, guides/your-first-script]
exercises: [find-your-own-commands, run-the-helper, which-one-runs]
setup: |
  allow_sudo
  mkdir -p shop/photos
  touch shop/photos/lamp.jpg shop/photos/desk.jpg
  printf '#!/bin/bash\necho "$(ls | wc -l) files in $PWD"\n' > shop/count-files.sh
---

Put it into the folder `~/bin`, make it executable, and add that folder to `PATH`, the list of folders in which Bash looks
for commands:

```run
mkdir -p ~/bin
cp shop/count-files.sh ~/bin/count-files
chmod +x ~/bin/count-files
echo 'export PATH="$HOME/bin:$PATH"' >> ~/.bashrc
. ~/.bashrc
```

Now its name is enough, in every folder:

```run
cd ~/shop/photos
count-files
```

```output
2 files in /home/learner/shop/photos
```

The line in `~/.bashrc` is needed only once, and works in every terminal you open from now on. The last command reads it
for the one that's open already. For the next script, copying and `chmod` are enough. On a Mac, write the line into
`~/.zshrc`.

## `~/bin` or `~/.local/bin`?

Both are usual. `~/.local/bin` is also where tools such as `pip` and `pipx` put their programs, so in `~/bin` you find
only your own. Debian and Ubuntu add either of them to `PATH` when you log in, if it exists at that moment. Fedora always
does.

## The name

It's what you'll type, so choose a short one, without `.sh`. Bash doesn't need the ending: the first line, `#!/bin/bash`,
says what runs the script. If you write it again in Python one day, the command stays the same.

Ask first whether the name is taken. If `type` says `not found`, it's free:

```run
type test
type count-orders
```

```output
test is a shell builtin
-bash: type: count-orders: not found
```

## The script stays in its project

Then make a link instead of a copy. Changes to the script count at once:

```sh
ln -s ~/shop/count-files.sh ~/bin/count-files
```

Give the full path of the script, and make the script itself executable. If the copy is still in `~/bin`, delete it first,
or `ln` says `File exists`. A script that uses files next to it has to
[find its own folder](/howto/folder-of-the-script/), and follow the link.

## For all users

`/usr/local/bin` is in everybody's `PATH`. `install` copies the script there and sets its permissions:

```run
sudo install -m 755 ~/bin/count-files /usr/local/bin/
rm ~/bin/count-files
count-files
```

```output
-bash: /home/learner/bin/count-files: No such file or directory
```

Bash remembers where it found a command and still looks in the old place. `hash -r` makes it search again:

```run
hash -r
count-files
```

```output
2 files in /home/learner/shop/photos
```

## Usual mistakes

- **`Permission denied`**: `chmod +x` is missing.
- **`~` in quotes**: with `PATH="~/bin:$PATH"`, Bash still finds your commands, but other programs don't. Inside quotes,
  write `$HOME`.
- **`:$PATH` forgotten.** Then Bash doesn't even find `ls`, and a new terminal has the same problem. Type
  `PATH=/usr/bin:/bin`, correct the line in `~/.bashrc`, and open a new terminal after that.
- **It's not found with `sudo` or in cron.** They have a `PATH` of their own. Write the full path:
  `sudo ~/bin/count-files`.
- **It works in the wrong folder.** The script starts in the folder where you are, not where it's stored.
