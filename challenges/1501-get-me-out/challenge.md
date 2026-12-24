---
id: get-me-out
title: Get me out of here
module: vi
concept: "The two modes of vi, and leaving it without saving"
introduces: [":q!"]
reuses: ["./", cat, "Ctrl+C", fg]
check: answer
answer_label: Version that is online
expected_answer: "1682"
show_solution: false
---

## Story

There is a notice at the top of the shop's website, and Nils wants to know which version of it is online. The
only program that says so is `~/change-notice.sh`, and it says it at the very end. Before that, it opens the
notice in an editor, in case you want to change it.

Nils has tried. It wasn't `nano` that opened but `vi`, he found no way out, and in the end he closed the whole
terminal. Now he asks you.

## Goal

Find out which version is online, and enter its number.

1. Start `./change-notice.sh`. It opens `~/notice.txt` in `vi`.
2. Type the word `hello`, letter by letter, and watch the screen. It isn't what you would expect from an
   editor.
3. Leave `vi` **without saving**. As soon as it is closed, the program prints the number.

What you save would go online, so `~/notice.txt` must be the same as before in the end. <kbd>Ctrl</kbd>+<kbd>C</kbd>
doesn't get you out this time.

## Hint 1

`vi` has two modes. In the first one, where it starts, letters are commands: `h` goes to the left, `e` to the
end of the word, and `l` to the right, twice. The `o` opened a new line and changed to the second mode,
in which letters are text. You are in that one now, so whatever you try next is written into the notice. The
first step is to get back to where letters are commands.

## Hint 2

<kbd>Esc</kbd> ends the writing. On a phone, it is a button below the terminal. Then type a colon, `:`. It
appears at the bottom of the screen, and there you can write a longer command and finish it with
<kbd>Enter</kbd>. `q` stands for quit.

If `vi` refuses, read what it says in the bottom line. "Write" means save.

## Hint 3

Press <kbd>Esc</kbd>, type `:q!` and press <kbd>Enter</kbd>. The `!` tells `vi` that you mean it: your changes
are thrown away. The number is in the line above your prompt.

## Explanation

In **`vi`**, the same key does different things, depending on the mode:

| Mode | A letter is | You get there with |
|---|---|---|
| normal mode, where `vi` starts | a command | <kbd>Esc</kbd> |
| insert mode | text | `i`, `o` and a few others |

That's why `hello` wasn't written. The first four letters only move the cursor, and the fifth one, `o`, opened a
new line for you to write in. Typing at random in normal mode really does change the text.

The way out is always the same, whatever has happened before:

1. <kbd>Esc</kbd>, to be in normal mode. If you are there already, it does no harm.
2. `:q!` and <kbd>Enter</kbd>, to leave without saving.

| Type | Does |
|---|---|
| `:q` | leaves, but only if nothing has changed. Otherwise `vi` says `No write since last change` |
| `:q!` | leaves and throws the changes away |

`:q!` puts you back to the last time the file was saved. The file on the disk hasn't been touched since then.

What usually goes wrong:

- **`:q!` is in the middle of the text.** `vi` was in insert mode. Press <kbd>Esc</kbd> first, then type it
  again. The letters in the text don't matter, as they are thrown away too.
- **Nothing helps, so you press <kbd>Ctrl</kbd>+<kbd>Z</kbd>.** That only pauses `vi`. `fg` brings it back.
- **You close the terminal.** That works too. But if you had changed something, Vim leaves a file such as
  `.notice.txt.swp` behind, and next time it asks you what to do about it.

The `~` signs at the left edge aren't part of the file. They mark the rows of the screen below its last line.

People who don't know `vi` rarely start it themselves. It is started for them: on many servers, `crontab -e`,
`visudo` and `git commit` open it. Most such programs first look at the variable `EDITOR`, so with
`export EDITOR=nano` in your `~/.bashrc` you meet `vi` less often. But some machines have no other editor, and
that's where the next challenge takes place.

There are several versions of `vi`. On most computers it is Vim or a small edition of it, on this machine it's
the one from BusyBox. Unless it says otherwise, everything in this part works in both.
