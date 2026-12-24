---
id: password-check
title: Good enough?
kind: script
level: Medium
topics: [conditions, regex]
check: state
edit: [password-check.sh]
---

## Task

New customers choose a password, and somebody has to tell them what is wrong with `tea`. Write
`~/password-check.sh`, which reads **one line from standard input** and checks it against these
rules:

| Rule | If not, the script says |
|---|---|
| at least 10 characters | `Too short` |
| at least one digit | `No digit` |
| at least one small letter | `No small letter` |
| at least one capital letter | `No capital letter` |
| no space anywhere, not even at the beginning or the end | `Contains a space` |
| the word `password` isn't part of it, in capital, small or mixed letters | `Contains the word password` |

- **Every rule is kept:** print `Good enough` and end with exit status 0.
- **Otherwise:** say everything that is wrong, one message per line, on the error output. Print
  nothing on the normal output and end with exit status 1.

```sh
echo 'tea4two' | ./password-check.sh
```

says `Too short` and `No capital letter`. The order of the messages doesn't matter. All other
characters are allowed, including `*`, `$` and `\`. "Letters" are the ones from A to Z.

## Hint 1

Six independent questions, so no `elif`: after the first problem the script has to go on asking. It
only has to remember that there was one. And be careful when you read the line. `read` likes to
change what it gets unless you tell it not to.

## Hint 2

`IFS= read -r password` keeps spaces at the ends and backslashes. `${#password}` is the length,
`[[ $password == *[0-9]* ]]` asks for a digit anywhere (`[a-z]` and `[A-Z]` work the same way), and
`${password,,}` is the whole thing in small letters.

## Explanation

A small function keeps the rules readable, one line each:

```sh
problems=0
complain() { echo "$1" >&2; problems=1; }

((${#password} >= 10)) || complain "Too short"
[[ $password == *[0-9]* ]] || complain "No digit"
…
[[ $password != *" "* ]] || complain "Contains a space"
```

In `[[ ]]`, the right side of `==` is a pattern, the same kind as for file names. `*[0-9]*` means
"something, a digit, something". The regular expression would be `[[ $password =~ [0-9] ]]`, without
the stars, because a regular expression may match anywhere.

It is tempting to put all rules into one expression. But then the script can only say "wrong", and
the customer has to guess.

The details that go wrong most often are in the reading:

- Without `-r`, `read` treats a backslash as special and drops it. A password of 10 characters
  suddenly has 9.
- Without `IFS=`, it removes spaces at the beginning and the end, so the script never sees them.

Why standard input and not an argument? Everyone on the machine can see the arguments of a running
program with `ps`, but nobody else sees what goes through a pipe. Your own shell still remembers
what you type, `echo` and password included. For real passwords, let the script ask: `read -rs`
doesn't show what is typed, and nothing ends up in the history.

`grep` works too, and is what you would use in a shell without `[[ ]]`:

```sh
printf '%s\n' "$password" | grep -q '[0-9]' || complain "No digit"
printf '%s\n' "$password" | grep -qi password && complain "Contains the word password"
```
