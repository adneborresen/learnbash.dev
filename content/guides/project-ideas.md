---
title: "Bash projects: ideas for your own scripts"
description: "Script ideas from half an hour to a weekend: what each one does, what it needs and where the trap is. With one small tool built from the first line to the last."
category: Start here
keywords: [bash projects, bash script ideas, shell scripting projects, linux projects for beginners, bash projects for beginners, what can i do with bash, useful bash scripts, bash script examples, automation ideas]
related: [guides/learning-plan, guides/script-template, guides/pitfalls, guides/test-your-scripts, guides/bash-or-python, guides/classic-exercises]
exercises: [guess-the-number, todo-list, tidy-downloads, rename-photos]
---

The best project is something that has annoyed you twice this week. You know exactly what it should do, and you'll use it. If
nothing comes to mind, take one of these.

## How to go about it

1. **Write down how you'll call it and what it prints**, before the first line of code: `note Call the printer`.
2. **Do it once by hand** at the prompt, until the commands work.
3. **Put them into a file.** Use it for a few days. Only then add what you've missed.
4. **Try to break it**: without arguments, with a name that has a space in it, twice in a row, and when the file isn't there.
5. **Let [ShellCheck](https://www.shellcheck.net) read it.**

## One of them, from start to finish

A command that keeps short notes. The first version is one line:

```run
cat > note <<'END'
#!/usr/bin/env bash
echo "$(date '+%F %R')  $*" >> ~/notes.txt
END
chmod +x note
./note Call the printer
./note "Lamps: order 20, not 200"
cat ~/notes.txt
```

```output
…  Call the printer
…  Lamps: order 20, not 200
```

After two days, you've opened `notes.txt` ten times to look something up. So `note` alone should show the last notes, and `note -s WORD`
should search. A [`case`](/syntax/case/) decides:

```run
cat > note <<'END'
#!/usr/bin/env bash
# Keeps short notes, each with its time.
set -euo pipefail

file=${NOTES:-$HOME/notes.txt}
touch "$file"

case ${1-} in
  "") tail -n 5 "$file" ;;
  -s) grep -iF -- "${2:?which word?}" "$file" ;;
  -*) echo "Usage: note TEXT | note | note -s WORD" >&2; exit 2 ;;
  *) echo "$(date '+%F %R')  $*" >> "$file" ;;
esac
END
./note -s LAMPS
./note -x || echo "exit status $?"
NOTES=shop.txt ./note Count the chairs
cat shop.txt
```

```output
…  Lamps: order 20, not 200
Usage: note TEXT | note | note -s WORD
exit status 2
…  Count the chairs
```

- `${1-}` is empty without an argument. With a plain `$1`, [`set -u`](/guides/strict-mode/) would stop the script.
- `touch` creates the file, so that the very first `note` doesn't end with an error.
- `-F` searches for the text as it is. Without it, a dot or a star in the word would be [special](/guides/regular-expressions/).
- `NOTES` lets you try the script without touching your real notes.

That's a finished tool, in 13 lines. [Put it into your PATH](/howto/run-a-script-from-anywhere/), and it works in every folder.

What could come next: deleting the last note, a file for each month, [a list of open tasks](/challenges/todo-list/).

## Checked for you

For these, a test on this site tells you whether your script does what it should, in the cases that you haven't thought of as well:

| | Scripts |
|---|---|
| Easy | [Copy with a date](/practice/backup-with-date/), [Celsius and Fahrenheit](/practice/temperature/), [Forwards and backwards](/practice/palindrome/), [Fizz, buzz](/practice/fizzbuzz/) |
| Medium | [Tidy the downloads](/practice/tidy-downloads/), [What kind of files?](/practice/count-by-extension/), [Disk alarm](/practice/disk-alarm/), [A secret message](/practice/caesar/), [Guess the number](/challenges/guess-the-number/) |
| Hard | [Photos by date](/practice/rename-photos/), [Noughts and crosses](/practice/tic-tac-toe/), [Options in any order](/practice/args-parser/), [Try again](/practice/retry/) |
| A project | [A to-do list](/challenges/todo-list/), [Log report](/challenges/log-report/), [Rotate the backups](/challenges/rotate-the-backups/), [The invoice run](/challenges/invoice-run/) |

The rest of this page is for your own computer. Nobody checks it there, except you.

## Half an hour to an hour

- **A new project folder.** `new shop` creates the folder with a `README.md`, a `.gitignore` and whatever else you always need. Uses
  [`mkdir`](/commands/mkdir/) and [here-documents](/syntax/here-document/). *The trap:* the folder exists already, and your script
  overwrites the README.
- **A kitchen timer.** `timer 4m tea` counts down on one line and beeps at the end. Uses [`sleep`](/commands/sleep/), `printf '\r'` and
  [arithmetic](/syntax/arithmetic/). *The trap:* `4m`, `90s` and `90` should all work, and `4x` shouldn't.
- **Which links are dead?** Reads a list of addresses and prints the status of each. Uses [`curl`](/commands/curl/) and [a loop over
  lines](/syntax/read-lines/). *The trap:* one server that never answers and stops everything. Give each a time limit.
- **Vocabulary cards.** A file with `la casa;the house` on each line, asked in random order. Uses [`shuf`](/commands/shuf/) and
  [`read`](/commands/read/). *The trap:* inside the loop, `read` takes your answer out of the file instead of from the keyboard. [Read
  line by line](/syntax/read-lines/) shows the way out.
- **Passwords you can remember.** Four random words out of a word list. Uses `shuf`. *The trap:* `$RANDOM` is no good for secrets. See [How
  do I make a password?](/howto/make-a-password/)

## An evening

- **Rename with a preview.** Shows every old name next to the new one, asks once, then renames. Uses [parameter
  expansion](/syntax/parameter-expansion/) and [`mv -n`](/commands/mv/). *The trap:* two files that would get the same name.
- **A time sheet.** `work start shop`, `work stop`, `work report`. Uses [dates as seconds](/guides/dates-and-times/) and
  [associative arrays](/syntax/associative-arrays/). *The trap:* two starts in a row, and work that goes on past midnight.
- **Where does the money go?** A line for each expense, and a sum per category at the end of the month. Uses [`awk`](/guides/awk-step-by-step/).
  *The trap:* Bash can't calculate with cents, and `12,50` isn't a number for `awk`.
- **A backup to a USB disk** that keeps a week of versions but copies only what's new. Uses [`rsync --link-dest`](/guides/backups/). *The
  trap:* the disk isn't plugged in, and the script fills your own.
- **The state of the machine on one page**: disk, memory, load, the last errors, failed logins. Uses [`df`](/commands/df/),
  [`free`](/commands/free/), [`journalctl`](/commands/journalctl/). *The trap:* it should also run where one of them [is
  missing](/howto/is-a-command-installed/).
- **The weather in one line.** Asks a free service such as Open-Meteo, which needs no account, and prints today's highs and lows. Uses
  [`curl` and `jq`](/guides/use-a-web-api/). *The trap:* no internet, and an answer that isn't JSON.
- **Tidy up in Git.** Lists the branches that are merged already and deletes them after one question. Uses `git branch --merged`. *The trap:*
  the branch you're on, and `main`, are in that list too.
- **Smaller pictures.** Makes a [small copy](/howto/convert-pictures/) of every photo in a folder, and only of the new ones the next time. Uses `find -newer` and
  [several at once](/guides/parallel/). *The trap:* names with spaces, and copies of the copies.

## A weekend

- **Your own website generator.** Every text file in a folder becomes a page with the same head and foot, and the front page lists them by date.
  Many real blogs began like this. Uses functions, [here-documents](/syntax/here-document/) and `sort`. *The trap:* a title with `&` or `<` in it.
- **A watchman for your websites.** Asks each one every five minutes, remembers the last state, tells you only about changes, and writes a small
  status page. Uses [`cron`](/guides/cron/) or [a timer](/guides/systemd-timers/). Begin with [Is the site up?](/challenges/is-the-site-up/) *The
  trap:* your own internet is down, and it reports twenty broken websites.
- **Set up a computer with one command.** Your programs, your settings, your aliases. Uses [`dotfiles`](/guides/dotfiles/) and
  [`apt`](/commands/apt/). *The trap:* it has to be [safe to run twice](/challenges/safe-to-repeat/). Try it in a container.
- **Snake.** Or Minesweeper, or something else for [fun in the terminal](/guides/fun-in-the-terminal/), or the Game of Life. Uses [`tput`](/commands/tput/), `read -t 0.1 -n 1` and arrays. *The trap:* after Ctrl+C, the
  terminal has no cursor any more. A [`trap`](/commands/trap/) brings it back.
- **A podcast catcher.** Reads the feeds that you like and downloads the new episodes. Uses `curl`, `xmllint` and a list of what you have already.
  *The trap:* a download that broke off halfway [looks like a finished one](/howto/download-many-files/).
- **Put a website live, and take it back.** Every version gets a folder of its own, and a link says which one counts. [Deploy and roll
  back](/challenges/deploy-and-roll-back/) has the core of it. *The trap:* somebody opens the page in the middle of it.

## Better not in Bash

Anything with windows and buttons, a web server that strangers use, data with several levels, and whatever takes longer than a second in a loop.
[Bash or Python?](/guides/bash-or-python/) says where the border is.

## Show it

A small tool that's finished is worth more than five that are half done, also in a job application. Finished means:

- `--help` says [how to use it](/challenges/how-do-i-use-this/), and a wrong call gives a clear message.
- It works with file names that have spaces, and it can be [stopped halfway](/challenges/clean-up-after-yourself/) without leaving a mess.
- A few [tests](/guides/test-your-scripts/) prove it, and run by themselves with each change.
- The README has three things: what it's for, one example with its output, and what it needs.
