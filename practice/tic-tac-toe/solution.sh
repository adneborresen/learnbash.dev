cat > ~/tictactoe.sh <<'EOF'
#!/bin/bash
# Usage: ./tictactoe.sh < MOVES   (one number from 1 to 9 per line)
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

player=X
moves=0
result="Not finished"
while read -r square || [ -n "$square" ]; do
  if [[ ! $square =~ ^[1-9]$ || ${board[square]} != . ]]; then
    echo "Not possible: $square" >&2
    continue
  fi
  board[square]=$player
  moves=$((moves + 1))

  if has_won "$player"; then
    result="$player wins"
    break
  elif ((moves == 9)); then
    result=Draw
    break
  fi

  if [ "$player" = X ]; then player=O; else player=X; fi
done

for row in 1 4 7; do
  echo "${board[row]} ${board[row + 1]} ${board[row + 2]}"
done
echo "$result"
EOF
./tictactoe.sh < game.txt
