# shellcheck shell=bash
. /usr/local/lib/learnbash/check-lib.sh
need_script tictactoe.sh executable

# One run for all games: one per line in $stdin. Game N leaves its output in .N.out and .N.err.
games=('1 2 5 3 9 4 6' '1 3 2 6 4 9 5' '1 2 3 5 4 7 6 9 8' '1 2 3 4 5 6 8 9 7' '5 5 1 abc 10 3 0 1 9 7 2' '7 1 8' '' '5 1 4 2 6 3')
# shellcheck disable=SC2016 # runs in the copy of the home folder
stdin=$(printf '%s\n' "${games[@]}" end) prepare='n=0
  mapfile -t games
  for game in "${games[@]:0:7}"; do
    n=$((n + 1))
for move in $game; do echo "$move"; done | ./tictactoe.sh > ".$n.out" 2> ".$n.err"
  done
  printf "%s\n" 5 1 4 2 6 3 > .last; exec < .last' seconds=20 run_script tictactoe.sh
printf '%s\n' "$out" > "$sandbox/.8.out"; printf '%s\n' "$err" > "$sandbox/.8.err"

ends() { # ends N RESULT ROW ROW ROW [REFUSED...]
  local result=$2 i lines last move row
  local how="With the moves ${games[$1 - 1]}"
  [ -n "${games[$1 - 1]}" ] || how="Without any moves"
  out=$(< "$sandbox/.$1.out") err=$(< "$sandbox/.$1.err")
  shift 2
  [ -n "$out" ] || fail "$how, the script prints nothing.${err:+  On the error output: ${err%%$'\n'*}}"
  mapfile -t lines <<<"$out"
  last=${lines[${#lines[@]} - 1]}
  [ "$last" = "$result" ] || fail "$how, the last line should be: $result  It is: $last"
  [ ${#lines[@]} = 4 ] || fail "$how, there should be four lines: three for the board and one for the result. There are ${#lines[@]}."
  for i in 0 1 2; do
    row=${lines[i]%"${lines[i]##*[![:space:]]}"}
    [ "$row" = "${*:i + 1:1}" ] || fail "$how, line $((i + 1)) of the board should be: ${*:i + 1:1}  It is: ${row:-(empty)}"
  done
  shift 3
  for move in "$@"; do
    [[ $'\n'$err$'\n' == *$'\n'"Not possible: $move"$'\n'* ]] || fail "$how, the error output should say: Not possible: $move  It says: ${err:-nothing}"
  done
  [ $# -gt 0 ] || [ -z "$err" ] || fail "$how, there is nothing to complain about. But the error output says: ${err%%$'\n'*}"
  [ $# = 0 ] || [ "$(grep -c '' <<<"$err")" = $# ] || fail "$how, there are $# impossible moves. The error output has $(grep -c '' <<<"$err") lines."
}
ends 1 'X wins' 'X O O' '. X .' '. . X'
ends 2 'O wins' 'X X O' 'X . O' '. . O'
ends 3 Draw 'X O X' 'X O X' 'O X O'
ends 4 'X wins' 'X O X' 'O X O' 'X X O'
ends 5 'X wins' 'O . X' '. X .' 'X . O' 5 abc 10 0 1
ends 6 'Not finished' 'O . .' '. . .' 'X X .'
ends 7 'Not finished' '. . .' '. . .' '. . .'
ends 8 'X wins' 'O O .' 'X X X' '. . .'
pass "Eight games, eight correct results. Nobody argues with this referee."
