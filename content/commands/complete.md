---
title: complete
description: Tells Bash what the Tab key should offer after a command, for example the actions and options of your own script.
category: Shell built-ins
keywords: [tab completion, autocomplete, custom completion, completion for my script, compgen, COMPREPLY, bash completion, press tab, suggestions, list all commands, tab completion not working]
usage: complete [OPTION]... NAME...
options:
  - flags: ["-W"]
    arg: WORDS
    text: Offer these words. They are separated by spaces and written in quotes.
  - flags: ["-F"]
    arg: FUNCTION
    text: Call this function at every press of Tab; it puts its suggestions into the array COMPREPLY.
  - flags: ["-f"]
    text: Offer the names of files.
  - flags: ["-d"]
    text: Offer only folders.
  - flags: ["-c"]
    text: Offer the names of commands.
  - flags: ["-u"]
    text: Offer the names of users.
  - flags: ["-v"]
    text: Offer the names of variables.
  - flags: ["-A"]
    arg: KIND
    text: Offer names of this kind, such as file, directory, function, signal or hostname.
  - flags: ["-X"]
    arg: PATTERN
    text: Leave out what matches this pattern. With ! in front, leave out everything else.
  - flags: ["-G"]
    arg: PATTERN
    text: Offer the files whose names match this pattern, such as '*.csv'.
  - flags: ["-o"]
    arg: SETTING
    text: Change the behaviour. nospace adds no space afterwards, plusdirs offers folders too, default falls back to file names.
  - flags: ["-p"]
    text: Print how completion is set for this command, or for all of them.
  - flags: ["-r"]
    text: Remove the completion for this command, or for all of them if none is named.
related: [guides/tab-completion, commands/bind, guides/keyboard-shortcuts, syntax/functions, guides/startup-files]
exercises: []
setup: |
  mkdir shops
  touch shops/leeds.conf shops/lisbon.conf shops/tokyo.conf
  printf 'order,total\n1001,29\n' > orders.csv
---

## A list of words

Suppose you have a script `shopctl` with four actions. One line lets Tab complete them:

```run
complete -W "start stop status restart" shopctl
```

Type `shopctl r` and press Tab: it becomes `shopctl restart`. After `shopctl st` there are three possibilities, so press Tab twice to see
them. The script doesn't have to exist for that; Bash only looks at the first word of the line.

`compgen` takes the same options and prints the suggestions, so you can test them without the Tab key. The beginning of the word comes
after `--`:

```run
compgen -W "start stop status restart" -- st
```

```output
start
stop
status
```

## Words that change

In single quotes, Bash works out the list again at every press of Tab. This offers a name for each file that is in the folder right now:

```run
complete -W '$(cd ~/shops && ls)' edit-shop
compgen -W '$(cd ~/shops && ls)' -- l
```

```output
leeds.conf
lisbon.conf
```

In double quotes, the list would be made once and stay the same. There's a second reason for the single quotes: `-W` expands its words
like a line of Bash, so a file called `$(reboot).conf` would run a command. In this form, the names are only text.

`-W` cuts the list at every space, so a file name with a space becomes two suggestions. For files, the next form is better.

## Only certain files

`-f` offers files, and `-X '!*.csv'` leaves out all that don't end in `.csv`. `-o plusdirs` adds the folders, so that you can get to
files further down:

```run
complete -f -X '!*.csv' -o plusdirs import-orders
complete -p import-orders
```

```output
complete -o plusdirs -f -X '!*.csv' import-orders
```

`-p` prints what is set, `complete -r import-orders` removes it.

## With a function

When the first word after the command needs other suggestions than the second, let Bash ask a function. It gets what you've typed of the
current word as `$2`. `COMP_CWORD` is the number of that word, counted from 0 for the command. The function puts the suggestions into the
array `COMPREPLY`:

```run
cat > deploy-completion.bash <<'END'
_deploy() {
  if [ "$COMP_CWORD" -eq 1 ]; then
    mapfile -t COMPREPLY < <(compgen -W '$(cd ~/shops && ls)' -- "$2")
  else
    mapfile -t COMPREPLY < <(compgen -W "staging live" -- "$2")
  fi
}
complete -F _deploy deploy
END
source deploy-completion.bash
```

Now `deploy li`, Tab, `l`, Tab gives `deploy lisbon.conf live`. A function can be tested by hand, too:

```run
COMP_CWORD=2
_deploy deploy l
echo "${COMPREPLY[@]}"
```

```output
live
```

Options, file names with spaces and completion for a script you share are in the guide
[Tab completion for your own commands](/guides/tab-completion/).

## Keep it

`complete` only affects this shell. For every new terminal, put the lines into `~/.bashrc`:

```sh
source ~/bin/deploy-completion.bash
```

If the package `bash-completion` is installed, as on most systems, you can also save the file as
`~/.local/share/bash-completion/completions/deploy`. It's loaded when you first press Tab after `deploy`.

## compgen as a lookup

Without `complete`, `compgen` answers questions about your shell:

| Command | Lists |
|---|---|
| `compgen -c gz` | all commands that start with `gz` |
| `compgen -b` | the built-in commands |
| `compgen -A function` | the functions that are defined |
| `compgen -v DB_` | the variables that start with `DB_` |
| `compgen -G '*.csv'` | the files that match a pattern |

The last one is useful in scripts, because it fails when nothing matches:

```run
if compgen -G '*.csv' > /dev/null; then echo "there is work to do"; fi
```

```output
there is work to do
```

## Usual mistakes

- **Tab does nothing for `git`, `apt` or `systemctl`.** Their completions come with the package `bash-completion`, which small servers and
  containers often don't have: `sudo apt install bash-completion`, then open a new terminal (in a container: `bash -l`).
- **Tab offers only file names.** That's what Bash does without a setting. `complete -p NAME` shows whether there is one. It has to be for
  the word you type: a completion for `deploy` isn't used for `./deploy.sh`, unless you add that name as well.
- **It worked yesterday.** The line was typed in a terminal and not saved in `~/.bashrc`.
- **A script has no effect.** A script that runs `complete` changes only itself. Load it with `source`.
- **`complete -r` without a name** removes all completions of this shell. Open a new terminal to get them back.
- **zsh**, the usual shell on a Mac, has its own system. After `autoload -U compinit bashcompinit; compinit; bashcompinit`, simple
  `complete` lines work there too.
