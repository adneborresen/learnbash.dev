---
id: tic-tac-toe
title: Noughts and crosses
kind: script
level: Hard
topics: [arrays, functions, loops]
check: state
edit: [tictactoe.sh]
---

## Task

Write `~/tictactoe.sh`, the referee for a game of noughts and crosses. The squares have numbers:

```
1 2 3
4 5 6
7 8 9
```

The script reads the moves from its standard input, one number per line. X begins, then the players
take turns. At the end it prints the board and the result, for example

```
X O .
. X .
O . X
X wins
```

with a space between the squares and a `.` for each empty one. The last line is one of these:

| Last line | When |
|---|---|
| `X wins` or `O wins` | somebody has three in a row: across, down or diagonally |
| `Draw` | the board is full, and nobody has three in a row |
| `Not finished` | there are no more moves, but the game could go on |

- The game ends with the winning move. Whatever comes after it in the input is ignored.
- A move that isn't possible, because the square is taken or it isn't a number from 1 to 9, is
  reported on the error output: `Not possible: 5`. It doesn't count, and the **same player** tries
  again with the next line.

Try it with a file of moves, or play at the keyboard and end with <kbd>Ctrl</kbd>+<kbd>D</kbd>.
`~/game.txt` is a finished game:

```sh
./tictactoe.sh < game.txt
```

## Hint 1

An array of nine squares is the board. Write the script in small steps: first only read the moves,
put X and O onto the board and print it. Then refuse the impossible ones. The question "has this
player won?" is a function of its own, asked after every move.

## Hint 2

There are only eight ways to win, so list them: `lines=("1 2 3" "4 5 6" … "3 5 7")`. The function
goes through the list, takes each entry apart with `read -r a b c <<< "$line"`, and compares the
three squares with the player. It answers with `return 0` or `return 1`. After a valid move, ask in
this order: has the player won? Is the board full? Only then is it the other player's turn.

## Explanation

The rules of the game are in the data:

```sh
board=("" . . . . . . . . .)
lines=("1 2 3" "4 5 6" "7 8 9" "1 4 7" "2 5 8" "3 6 9" "1 5 9" "3 5 7")

has_won() { # has_won PLAYER
  local line a b c
  for line in "${lines[@]}"; do
    read -r a b c <<< "$line"
    [ "${board[a]}${board[b]}${board[c]}" = "$1$1$1" ] && return 0
  done
  return 1
}
```

Position 0 of the board stays unused, so a square has the same number in the script as in the game.
That saves you from subtracting 1 everywhere and from forgetting it once. In the
brackets of an ordinary array, `a` works without the `$`, because positions are arithmetic.

`has_won` prints nothing. It answers with its exit status, so it can be used like any command:
`if has_won "$player"; then`.

The order of the questions after a move decides the difficult case. Nine moves fill the board, and
the ninth can be a winning one. If you ask for the full board first, that game is a `Draw`.

An impossible move is skipped with `continue`, *before* the players change. If the change is at the
top of the loop, a typing mistake costs a turn. And the test comes before the array is used:

```sh
if [[ ! $square =~ ^[1-9]$ || ${board[square]} != . ]]; then
```

`||` stops at the first part that is true. So `board[square]` is only looked at when `square` is
really a digit. Otherwise a word like `abc` would count as the name of an empty variable, and that
is square 0.

The loop begins with `while read -r square || [ -n "$square" ]`. If the last line of a file doesn't
end with a newline, `read` reports failure although it has read the move. The second part saves it.

With `players=(O X)`, the turn follows from the number of moves: `player=${players[moves % 2]}` for
the move with that number, counted from 1. There is nothing to swap, and nothing that can get out of
step.
