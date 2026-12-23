cat > ~/tictactoe.sh <<'EOF'
#!/bin/bash
board=("" . . . . . . . . .)
lines=("1 2 3" "4 5 6" "7 8 9" "1 4 7" "2 5 8" "3 6 9" "1 5 9" "3 5 7")
has_won() {
  local line a b c
  for line in "${lines[@]}"; do
    read -r a b c <<< "$line"
    [ "${board[a]}${board[b]}${board[c]}" = "$1$1$1" ] && return 0
  done
  return 1
}
show() { echo "${board[*]:1:3}"; echo "${board[*]:4:3}"; echo "${board[*]:7:3}"; }
moves=0 result="Not finished"
lines=("1 2 3" "4 5 6" "7 8 9" "1 4 7" "2 5 8" "3 6 9")
player=X
while read -r m; do
  if [[ ! $m =~ ^[1-9]$ || ${board[m]} != . ]]; then echo "Not possible: $m" >&2; continue; fi
  board[m]=$player
  moves=$((moves + 1))
  if has_won "$player"; then result="$player wins"; break; fi
  if ((moves == 9)); then result=Draw; break; fi
  if [ $player = X ]; then player=O; else player=X; fi
done
show
echo "$result"
EOF
