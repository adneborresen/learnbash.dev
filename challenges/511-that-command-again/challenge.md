---
id: that-command-again
title: That command again
module: your-shell
concept: "Finding an earlier command in the history"
introduces: [history]
reuses: [grep, "|", quoting]
check: answer
answer_label: Pause in seconds
expected_answer: "45"
---

## Story

The spring newsletter is ready for its second round. If the mails go out too fast, the mail provider
blocks the shop. Last time the pause between two mails was just right, but nobody wrote the number
down. You do know that you typed it yourself, on your old machine, three weeks ago. Your command
history from there has been copied here.

## Goal

Find the command that sent the newsletter "Spring sale 2027" to **all customers** (`customers.txt`),
and enter the number that follows `--pause`.

This terminal was already open when the history arrived. So type `bash` first and wait for the
prompt: a new shell reads the saved history when it starts.

Only look the command up. Don't run it again, or everybody gets the mail twice.

## Hint 1

Bash remembers what you type. The arrow key ↑ brings back one command after the other, but this one
is far back. There is a way to see them all, and a way to search.

## Hint 2

`history` prints all remembered commands with their numbers. It's a long list, so filter it with a
tool you know. Or press <kbd>Ctrl</kbd>+<kbd>R</kbd> and type a part of the command: Bash shows the
latest one that contains it.

## Hint 3

Run `history | grep "Spring sale 2027"`, and read each line to the end: who was it sent to?

With <kbd>Ctrl</kbd>+<kbd>R</kbd>, type `Spring sale`. Press <kbd>Ctrl</kbd>+<kbd>R</kbd> again for
the next older match, until you see the one with `customers.txt`. <kbd>Ctrl</kbd>+<kbd>C</kbd>
leaves the search without running anything.

## Explanation

Bash keeps a list of the commands you type. When you close the terminal, it saves the list in
`~/.bash_history`, and a new shell reads it from there.

| Keys or command | What it does |
|---|---|
| ↑ and ↓ | go back and forth, one command at a time |
| <kbd>Ctrl</kbd>+<kbd>R</kbd>, then some text | the latest command that contains the text |
| <kbd>Ctrl</kbd>+<kbd>R</kbd> again | the next older one |
| `history` | the whole list, with numbers |
| `history 20` | the last 20 |
| `!!` | the previous command, run again |

While you search with <kbd>Ctrl</kbd>+<kbd>R</kbd>, the prompt changes to `(reverse-i-search)`.
Three ways out of it:

- <kbd>Enter</kbd> runs the command shown **at once**.
- → or ← puts it on the command line, so that you can change it first. That's the one to get used
  to.
- <kbd>Ctrl</kbd>+<kbd>C</kbd> cancels.

The first match isn't always the one you want. Here, you had searched the replies for the same words
later, and a test with a pause of 1 second went to `test-group.txt` before the real mailing. Read
the whole line before you trust it. (With `history | grep …`, the last line is the search itself. It
is in the history by then, too.)

Two things to know about the history. It is a plain file, so a password typed as part of a command
is stored there, readable for anyone who gets the file. And with two terminals open, each keeps its
own list until you close it, so a command from one doesn't show up in the other.

If you find yourself searching for the same command every week, give it an alias, or put it into a
script. That's what the next part is about.
