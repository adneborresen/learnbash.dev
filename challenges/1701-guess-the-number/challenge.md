---
id: guess-the-number
title: Guess the number
module: projects
concept: "Project: a game that copes with whatever people type"
introduces: []
reuses: [read, while, if, else, "(( ))", "$(( ))", "[ ]", case, "? [ ]", continue, "|| exit", exit, variables, "$( )", "#!", chmod]
check: state
edit: [guess.sh]
other_ways:
  a-function-and-a-regex: "`[[ … =~ … ]]` compares with a pattern as `grep -E` knows it, without starting a program."
---

## Story

On Saturdays, the queue at the till is long, and the children in it get bored. On the counter stands a jar
of glass marbles, and beside it an old computer that nobody uses. Dilnoza would like to have a game on it:
how many marbles are in the jar? Whoever finds out gets one.

## Goal

Write `~/guess.sh`. The number of marbles, from 1 to 100, is in `~/marbles.txt`. A game looks like this:

```
$ ./guess.sh
How many marbles are in the jar? 50
Too low
How many marbles are in the jar? lots
Please type a whole number
How many marbles are in the jar? 75
Too high
How many marbles are in the jar? 62
Correct! Guesses: 3
```

- The script asks, reads one line, and answers `Too low`, `Too high` or `Correct!` with the number of
  guesses. How it asks is up to you. The answers should be exactly these.
- **A guess consists of digits only.** For anything else, such as a word, `-5`, `7.5` or just
  <kbd>Enter</kbd>, it says `Please type a whole number` and asks again. That doesn't count as a guess.
- **Seven guesses at most.** If the seventh is wrong as well, `Too low` or `Too high` is followed by
  `Out of guesses. There are 62 marbles.` with the real number, and the game is over.
- **If somebody walks away:** when there is no more input, because someone presses
  <kbd>Ctrl</kbd>+<kbd>D</kbd>, the script ends too, without another answer.
- **The exit status** is 0 after a correct guess, and 1 however else the game ends.

The check plays several games, with other numbers and other guesses.

## Hint 1

Begin with a script for a single guess. It reads the number of marbles from the file and one line from the
keyboard, and gives one of the three answers. When that is right, put a loop around it, and let it count.
Leave the lines that aren't numbers for last.

## Hint 2

Each line that comes in goes through the same questions, in this order: Is there a line at all? Is it a
number? Is it the right one? Too low? A line that isn't a number goes back to the start of the loop before
anything is counted.

`read` fails when there is no more input. And how do you recognise a whole number? By what isn't in it:
`[!0-9]` stands for one character that is not a digit.

## Hint 3

This is the frame. The comments are for you to fill in:

```sh
number=$(cat ~/marbles.txt)
guesses=0
while (( guesses < 7 )); do
  read -r -p "How many marbles are in the jar? " guess || exit 1
  # Empty, or something that isn't a digit in it? Say so, and continue.
  guesses=$((guesses + 1))
  # Right? Say so, and leave with 0. Otherwise: too low or too high?
done
# You only get here after seven wrong guesses.
```

Then play against your script: with a word, an empty line, `9`, `08`, and with seven wrong guesses.

## Explanation

The heart of the script is a loop in which every line passes the same questions, from the worst case to the
best:

```sh
while (( guesses < 7 )); do
  read -r -p "How many marbles are in the jar? " guess || exit 1
  case $guess in
    "" | *[!0-9]*)
      echo "Please type a whole number"
      continue
      ;;
  esac
  guesses=$((guesses + 1))
  if [ "$guess" -eq "$number" ]; then
    …
```

- **No line:** `read` fails at the end of the input. Without `|| exit 1`, the variable is empty, the script
  asks again, gets nothing again, and prints `Please type a whole number` for ever.
- **Not a number:** the pattern `*[!0-9]*` means "somewhere in it is a character that isn't a digit". An empty
  line has no characters at all, so it needs a pattern of its own.
- **Only then** does the guess count.

What if you leave out the check for digits? `(( guess < number ))` doesn't complain about a word. It takes it for the
name of a variable, and one that doesn't exist counts as 0. So `lots` would be too low. And a child who types
`number` has won, because that is the name of the variable with the right answer.

The second trap is a guess such as `08`. It has only digits, but `(( ))` takes a 0 in front as a sign for base 8,
where there is no digit 8:

```
./guess.sh: line 16: ((: 08: value too great for base (error token is "08")
```

A comparison that fails with an error isn't true, so the script goes on to the next question. If "correct" is
what remains in the last `else`, every error wins a marble. That's why it is better to ask for the good outcome
and let the `else` catch the rest. `[ 08 -lt 62 ]` has no trouble with the zero, and neither has
`(( 10#$guess < number ))`, which says that the number is in base 10.

You don't have to sit at the keyboard to test such a script. `read` takes its lines from a pipe as well:

```sh
printf '%s\n' 50 lots 75 62 | ./guess.sh
```

Is seven enough? Yes, if you always guess the middle. Each answer halves what is left: from 100 possible numbers
to 50, 25, 12, 6, 3, 1. The seventh guess is that one.
