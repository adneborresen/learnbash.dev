---
title: Tab completion for your own command
description: "Teach Bash what Tab should suggest for your script: a fixed list, a function for options and files, where to put it, and how to test it."
category: Write better scripts
keywords: [bash completion, autocomplete, complete -W, complete -F, compgen, COMPREPLY, COMP_WORDS, completion script, bash_completion, suggest arguments, custom completion]
related: [commands/complete, guides/command-line-options, guides/startup-files, syntax/arrays, guides/keyboard-shortcuts]
exercises: []
setup: |
  cat > /usr/local/bin/stock <<'XSETUPX'
  #!/usr/bin/env bash
  # stock: what is on the shelves
  usage() {
    echo "Usage: stock add ITEM PIECES"
    echo "       stock remove ITEM"
    echo "       stock report [--shop NAME] [--file FILE.csv]"
  }
  case ${1:-} in
    add | remove | report) echo "stock: this practice version only prints: $*" ;;
    --help) usage ;;
    *) usage >&2; exit 2 ;;
  esac
  XSETUPX
  chmod 755 /usr/local/bin/stock
  printf 'bookend,14\ndesk-lamp,2\ndesk-oak,3\ntray,0\n' > stock.csv
  mkdir -p exports
  touch exports/may.csv 'exports/june 2026.csv' notes.txt
---

Bash completes the names of commands and files by itself. What comes after your own command, it can't know: which
sub-commands there are, which options, which values. You can tell it, and this guide does it for a command called
`stock`:

```run
stock --help
```

```output
Usage: stock add ITEM PIECES
       stock remove ITEM
       stock report [--shop NAME] [--file FILE.csv]
```

The program itself doesn't change. Completion is a separate list or function that your shell knows.

## A fixed list: complete -W

```run
complete -W 'add remove report' stock
```

Try it: type `stock a` and press Tab, and Bash fills in `add`. Type `stock re` and press Tab twice to see both
words that begin like this.

For a command that takes one word from a short list, that's all you need. The
[page about complete](/commands/complete/) shows more of these one-line forms, such as `complete -d` for
folders.

Here it isn't enough. Bash now suggests the same three words everywhere, also after `stock report --file`.

## See the suggestions without Tab: compgen

`compgen` prints what would be suggested. The words come after `-W`, and what has been typed so far after `--`:

```run
compgen -W 'add remove report' -- re
compgen -d -- e
compgen -f -X '!*.csv' -- exports/m
```

```output
remove
report
exports
exports/may.csv
```

| Written | Suggests |
|---|---|
| `compgen -W 'one two' -- "$cur"` | Words from the list |
| `compgen -f -- "$cur"` | Files and folders |
| `compgen -d -- "$cur"` | Folders only |
| `compgen -f -X '!*.csv' -- "$cur"` | Files, without those that don't end in `.csv` |
| `compgen -u -- "$cur"` | Users of this machine |

It's the tool from which you build the next step.

## A function that looks at the line

When you press Tab, Bash can call a function of yours. It gives it the line, and takes the suggestions out of an
array:

| Name | Contents |
|---|---|
| `COMP_WORDS` | The words of the line, as an array. `COMP_WORDS[0]` is the command |
| `COMP_CWORD` | The number of the word in which the cursor is |
| `$2` | What has been typed of this word |
| `$3` | The word before it |
| `COMPREPLY` | Empty at first. What you put into it is suggested |

This is the whole completion for `stock`, in a file of its own:

```run
cat > stock.bash <<'END'
# shellcheck shell=bash
# Tab completion for the command stock

_stock() {
  local cur=$2 prev=$3 item
  COMPREPLY=()

  # the value of an option
  case $prev in
    --shop)
      mapfile -t COMPREPLY < <(compgen -W 'bergen malmo oslo' -- "$cur")
      return ;;
    --file)
      compopt -o filenames
      mapfile -t COMPREPLY < <(
        compgen -d -- "$cur"
        compgen -f -X '!*.csv' -- "$cur"
      )
      return ;;
  esac

  # the first word: a sub-command
  if (( COMP_CWORD == 1 )); then
    mapfile -t COMPREPLY < <(compgen -W 'add remove report --help' -- "$cur")
    return
  fi

  # everything else depends on the sub-command
  case ${COMP_WORDS[1]} in
    report)
      mapfile -t COMPREPLY < <(compgen -W '--shop --file' -- "$cur") ;;
    remove)
      while IFS=, read -r item _; do
        if [[ $item == "$cur"* ]]; then COMPREPLY+=("$item"); fi
      done < ~/stock.csv ;;
  esac
}
complete -F _stock stock
END
source ./stock.bash
complete -p stock
```

```output
complete -F _stock stock
```

`complete -F _stock stock` says: for the command `stock`, ask the function `_stock`. It takes the place of the list
from before. Now try `stock remove d` and `stock report --f` with Tab.

### How it decides

The order matters. First comes the word before the cursor: after `--shop` only a shop makes sense, whatever the
sub-command is. Then the position: the second word of the line is a sub-command. Then the rest. If nothing fits,
`COMPREPLY` stays empty and Bash suggests nothing.

`mapfile -t COMPREPLY < <(…)` puts each line of the output into the array as one element. You'll often see
`COMPREPLY=( $(compgen …) )` instead. That's older, and cuts a file name with a space into two suggestions.

### Files

`compopt -o filenames` tells Bash that these suggestions are names of files. It then puts a `/` behind folders and
a backslash in front of spaces, so `june 2026.csv` arrives as one argument.

`compgen -d` is there so that you can go into folders. Without it, only files in the current folder that end in
`.csv` would be found.

If your command takes files of any kind, you don't need any of this: with `complete -o default -F _stock stock`,
Bash completes file names as usual whenever your function has no suggestion.

### Words that come from a file

For `stock remove`, the items are read when Tab is pressed, so the list is always up to date. It's a loop, and
not `compgen -W "$(cut -d , -f 1 stock.csv)"`, for a reason: `-W` expands its words once more, like a line of
Bash.

```run
compgen -W 'tray $(whoami)'
```

```output
tray
learner
```

`whoami` was run. In a list that you write yourself, that does no harm. In a list from a file or a server,
somebody else could put [a command](/guides/secure-scripts/) there, and pressing Tab would start it.

Keep the function fast. A list from a slow server makes the terminal hang at every Tab: save it in a file and read
that.

## Where the file goes

**In `~/.bashrc`**, which works everywhere:

```sh
echo 'source ~/stock.bash' >> ~/.bashrc
```

**In the folder of bash-completion**, if that's installed. It's the package that completes the options of `grep`,
`ssh` and many others, and it comes with most Linux systems. It loads a file when you press Tab after that command
for the first time, so your shell doesn't start more slowly:

```run
folder=~/.local/share/bash-completion/completions
mkdir -p "$folder"
cp stock.bash "$folder/stock"
```

The file must be named like the command. For all users of a machine, the folder is
`/usr/local/share/bash-completion/completions`.

If you hand your command to others, put this file next to it. Some commands print
their own completion: `gh completion -s bash` and `kubectl completion bash` show a script like the one above.

## Test it without pressing Tab

The function only reads variables, so a script can set them, call it and look at the result:

```run
cat > test-completion.sh <<'END'
#!/usr/bin/env bash
source ./stock.bash
compopt() { :; }   # only works while Tab is being handled

# suggest WORD...: what would be suggested at the end of this line?
suggest() {
  COMP_WORDS=("$@")
  COMP_CWORD=$(( $# - 1 ))
  _stock "$1" "${COMP_WORDS[COMP_CWORD]}" "${COMP_WORDS[COMP_CWORD - 1]}"
  echo "$* -> ${COMPREPLY[*]:-nothing}"
}

suggest stock re
suggest stock remove desk
suggest stock report ''
suggest stock report --shop b
suggest stock report --file exports/m
suggest stock report --file notes
END
bash test-completion.sh
```

```output
stock re -> remove report
stock remove desk -> desk-lamp desk-oak
stock report  -> --shop --file
stock report --shop b -> bergen
stock report --file exports/m -> exports/may.csv
stock report --file notes -> nothing
```

An empty word, `''`, stands for "after a space, nothing typed yet". `notes.txt` is in this folder, and isn't suggested,
because it's no `.csv` file.

To see what happens at a real Tab, let the function write to a file:
`declare -p COMP_WORDS COMP_CWORD >> ~/tab.log`. Don't use `echo` without a file in it. The text would appear in the
middle of the line you're typing.

## Usual mistakes

- **Nothing happens.** `complete -p stock` shows what Bash knows about the command. `no completion specification`
  means that the file wasn't loaded in this shell. `./stock` and `stock` are treated the same, but an alias with
  another name isn't: it needs a `complete` line of its own.
- **`--shop=o` isn't completed.** Bash cuts words at `=` too, so the word before `o` is `=`. This line below
  `local` puts it right:
  `if [[ $prev == = ]]; then prev=${COMP_WORDS[COMP_CWORD - 2]}; fi`.
- **A suggestion with a space arrives as two arguments.** Bash adds backslashes to file names only. For other words, do
  it yourself: `printf -v item '%q' "$item"` in the loop, before `item` is compared.
- **The function was changed and Tab does the same as before.** Load the file again with `source`.
- **It works in your terminal and not on a Mac.** `mapfile` and `compopt` need Bash 4, and the Bash of macOS is older.
  The standard shell there is zsh, which has a completion system of its own.
- **Completion is a help, not a check.** People can still type anything. Your command has to look at its arguments
  itself: see [arguments and options](/guides/command-line-options/).
