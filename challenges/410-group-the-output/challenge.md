---
id: group-the-output
title: "One destination for all"
module: streams
concept: "Braces group commands, so one redirection covers them all"
introduces: ["{ }"]
reuses: [">", echo, grep, wc, cat, "~"]
check: state
---

## Story

Before work starts, the warehouse team looks at the briefing on the big screen. Zanele puts it
together every morning from the day's orders in `~/orders.txt`: a title, the express orders, another
title, the number of all orders.

She uses four commands and copies the pieces into one file by hand.

## Goal

Create `~/briefing.txt` with the output of these four steps, in this order:

1. the title `EXPRESS TODAY`
2. all lines with `express` from `~/orders.txt`
3. the title `ALL ORDERS`
4. the number of lines in `~/orders.txt`, as `wc -l` prints it

Several commands fit on one line with `;` between them. It means the same as pressing
<kbd>Enter</kbd>. Try this and look at what ends up in the file:

```sh
echo "one"; echo "two"; echo "three" > ~/test.txt
```

## Hint 1

`>` belongs to one command only, the one it is written with. In the example that is the last `echo`.
You want one `>` that counts for all four commands together.

## Hint 2

Braces turn several commands into a group, and a redirection behind the group catches everything it
prints: `{ FIRST; SECOND; } > FILE`. Put spaces around the braces, and a `;` after the last command
as well.

## Hint 3

Fill in the two missing commands:

```sh
{ echo "EXPRESS TODAY"; grep …; echo "ALL ORDERS"; wc …; } > ~/briefing.txt
```

The second is `grep express ~/orders.txt`, the fourth `wc -l ~/orders.txt`. If Bash answers with a
`>` and waits, the last `;` is missing: press <kbd>Ctrl</kbd>+<kbd>C</kbd> and try again.

## Explanation

**`{ …; }`** makes a group of commands. They run one after the other as usual, but the group has a
single output. Bash opens the file once, and each command continues where the one before it stopped.

Compare the three ways:

| You type | In the file |
|---|---|
| `echo one; echo two > f` | only `two`; `one` is on the screen |
| `echo one > f; echo two > f` | only `two`; the second `>` emptied the file |
| `{ echo one; echo two; } > f` | both |

With `>` for the first command and `>>` for all the others you get the same file. But then the name is
there four times, and one forgotten arrow destroys the result.

Bash is strict about how you write a group:

- a **space after `{`**. `{echo` would be the name of a command, and you get a syntax error.
- a **`;` before `}`**, or a new line. Without it, `}` is just another word for the last command to
  print. Bash then doesn't know that the group is finished and asks for more with `>`.

You can also spread the group over several lines:

```sh
{
  echo "EXPRESS TODAY"
  grep express ~/orders.txt
} > ~/briefing.txt
```

Everything you know about streams works with a group: `{ …; } > file 2>&1` includes the error
messages, and `{ …; } | tee file` shows the output too.
