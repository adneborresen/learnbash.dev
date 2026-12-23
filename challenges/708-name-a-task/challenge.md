---
id: name-a-task
title: Name a task
module: loops-functions
concept: "Giving several commands one name: functions"
introduces: [functions]
reuses: [echo, "#!", "./"]
check: state
edit: [coupons.sh]
---

## Story

A sheet with four coupons goes into every parcel. `~/coupons.sh` prints it. Below each coupon come the
same three lines: until when it's valid, a line to cut along, and an empty line. In January somebody
changed the date from 31 December to 31 March, but only in three of the four places. Since then,
every coupon for free delivery has been out of date before the parcel left the building.

## Goal

The coupons are being extended until **30 June**. Change `~/coupons.sh` so that each of the four
ends with exactly these three lines (the last one is empty):

```
Valid until 30 June. One coupon per order.
- - - - - - - 8< - - - - - - -

```

This time, make sure that nobody can forget a place again:

- The three `echo` commands for these lines are in the script **only once**, in a function called
  `coupon_end`.
- The script uses this function after each of the four coupons.

The coupons themselves, and their order, stay the same.

## Hint 1

Look at the script with `cat ~/coupons.sh`. The same three commands are there four times. If they had
a name, like a command, you could write the name four times and the commands once.

## Hint 2

A **function** is a name for a group of commands:

```sh
greeting() {
  echo "Good morning."
  echo "The shop is open."
}

greeting
greeting
```

The first part only says what `greeting` means. It prints nothing. After that, `greeting` works like
any command, and here it runs twice.

## Hint 3

Put the function near the top, above the first coupon:

```sh
coupon_end() {
  echo "Valid until 30 June. One coupon per order."
  …
}
```

The other two `echo` lines go where the dots are. Then replace the three lines below every coupon
with one line: `coupon_end`.

## Explanation

A **function** gives a name to a group of commands. There are two steps:

```sh
coupon_end() {                 # 1. say what the name means
  echo "Valid until 30 June. One coupon per order."
  echo "- - - - - - - 8< - - - - - - -"
  echo
}

echo "Free tea with any mug"
coupon_end                     # 2. use it, as often as you like
```

The first step runs nothing; Bash only remembers the commands. The brackets `()` belong there, and
nowhere else. When you use the function, you write its name alone, as with any command.

Bash reads a script from top to bottom, so the function has to stand **above** the first line that
uses it. Otherwise Bash doesn't know the name yet and says `coupon_end: command not found`. That's
why functions are usually at the beginning of a script.

What you gain:

- **One place to change.** Three copies with the new date and one with the old can't happen any more.
- **A name instead of a riddle.** `coupon_end` tells the next reader what happens there. The details
  are elsewhere, for those who need them.

Mistakes that Bash reports in its own way:

| Mistake | Message |
|---|---|
| `coupon_end()` where you want to use it | `syntax error near unexpected token …`, because Bash expects a `{` after it |
| `{echo hello` without a space after `{` | ``syntax error near unexpected token `{echo'`` |
| `{ echo hello }` on one line, without `;` before `}` | `syntax error: unexpected end of file` |

A function lives only in the shell that read it. Your prompt doesn't know `coupon_end` after you have
run the script. You can also define functions at the prompt, or in `~/.bashrc`, next to your aliases.
An alias is only a shorter way to write something. A function can hold loops, conditions and, as you'll
see next, arguments.
