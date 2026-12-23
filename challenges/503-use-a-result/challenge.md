---
id: use-a-result
title: Use a result
module: your-shell
concept: "Putting a command's output into another command"
introduces: ["$( )"]
reuses: [variables, quoted variables, echo, cat, grep, wc, "|", "<", ">"]
check: state
---

## Story

Before each shift change, the shop writes a one-line status for the next team. Yusuf used to count
the orders, copy the numbers down and type the line himself. On Monday he typed 71 instead of 17,
and the warehouse called in two extra people.

## Goal

Write `~/status.txt` with exactly one line in this form:

```
Version V: N of M orders open
```

- `V` is the text in `~/version.txt`
- `N` is the number of lines with the word `open` in `~/orders.txt`
- `M` is the number of all lines in `~/orders.txt`

Don't type any of the three yourself. Let Bash run the commands that know them and put their results
into the line.

## Hint 1

You already know a command for each of the three. Run them one by one and look at what they print.
What is missing is a way to put that output into the middle of a sentence.

## Hint 2

Bash replaces `$(COMMAND)` with whatever COMMAND prints. It also works inside double quotes:
`echo "Version $(cat ~/version.txt)"`. A whole pipeline fits between the brackets as well.

## Hint 3

Fill in the last count yourself, it works like the others:

```sh
echo "Version $(cat ~/version.txt): $(grep open ~/orders.txt | wc -l) of $(…) orders open" > ~/status.txt
```

For all lines, use `wc -l < ~/orders.txt`. With the `<` it prints only the number, without the
file's name.

## Explanation

**`$(…)`** is called *command substitution*. Bash runs the command between the brackets first, takes
what it prints, and puts that text in its place. Then it runs the outer command:

```sh
echo "Version $(cat ~/version.txt)"     # you type this
echo "Version 4.12.7"                   # echo gets this
```

The line break at the end of the output is removed, so the text fits into the middle of a line.

You can also keep a result in a variable and use it several times:

```sh
open=$(grep open ~/orders.txt | wc -l)
echo "$open orders to pack"
```

Three things to watch for:

- **Single quotes switch it off**, just as they do for variables. `echo '$(cat ~/version.txt)'`
  prints exactly that text.
- **Look at the output first.** `wc -l ~/orders.txt` prints the number and the file's name, so both
  would end up in your sentence.
- **`$(code)` is not `$code`.** With round brackets Bash tries to run a command called `code`.

A result can contain spaces, like any value. So the rule for variables applies here too: put double
quotes around it, `mkdir "$(cat name.txt)"`.

In older scripts you will see the same thing written with backticks: `` `cat ~/version.txt` ``. It
works, but it is hard to read, and hard to put one inside another.
