---
id: only-if
title: Ask before you act
module: first-scripts
concept: "Running commands only if another command succeeds"
introduces: [if]
reuses: ["$?", "$1", grep, ">>", echo]
check: state
edit: [door.sh]
---

## Story

When someone holds a badge to the reader at the stockroom door, the reader runs `~/door.sh` with the
number of the badge. The script looks the number up in `~/badges.txt`, writes it in the log and
opens the door. But it opens for every badge, even for lost ones that were taken off the list.

## Goal

Change `~/door.sh` so that it only acts if the badge is on the list:

- `./door.sh 2041`: this badge is in `~/badges.txt`, so everything happens as now. The number is
  added to `~/door-log.txt`, and the script prints `Door open.`
- `./door.sh 2999`: this badge isn't in the list. Nothing is added to the log, and the script
  doesn't print `Door open.`

The command that looks up the badge is right as it is. Leave `~/badges.txt` alone.

## Hint 1

The script already searches the list, but takes no notice of the result. `grep` reports it in its
exit status: 0 if it found the badge, 1 if it didn't. Two commands should depend on that.

## Hint 2

`if` runs a command and looks at its exit status. Everything between `then` and `fi` only runs if
the command succeeded:

```sh
if COMMAND; then
  first command
  second command
fi
```

## Hint 3

The `grep` that is already there becomes the command after `if`:

```sh
if grep "badge $1 " ~/badges.txt; then
```

Put the two other lines below it, and `fi` on the last line. Then try `./door.sh 2041` and
`./door.sh 2999`.

## Explanation

**`if`** runs the command that follows it. If its exit status is 0, Bash runs the commands between
**`then`** and **`fi`** (`if` backwards). With any other status it skips them and goes on after `fi`.

```sh
if grep "badge $1 " ~/badges.txt; then
  echo "$1" >> ~/door-log.txt
  echo "Door open."
fi
```

So `if` doesn't look at what the command prints, and there are no special "conditions" to learn. Any
command will do: `if cp …`, `if diff …`, or `if` with one of your own scripts.

The first command still prints its output. Here that is handy, as it shows whose badge it is. When
it isn't, send it away: `if grep … > /dev/null; then`.

You could write this with `&&`, but `if` is clearer as soon as more than one command depends on the
answer. Bash doesn't care about the spaces in front of the lines in between. They show people what
belongs together.

Common mistakes, and what Bash says:

| Mistake | Message |
|---|---|
| `fi` is missing | `syntax error: unexpected end of file` |
| No `;` or new line before `then` | ``syntax error near unexpected token `fi'`` |
| Square brackets around the command: `if [ grep … ]` | `[: … binary operator expected` or `[: too many arguments` |

Brackets do exist, for another purpose: you'll meet them soon.
