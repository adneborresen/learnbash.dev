cat > ~/tictactoe.sh <<'EOF'
#!/bin/bash
b=("" . . . . . . . . .)
three() { [ "${b[$1]}${b[$2]}${b[$3]}" = "$player$player$player" ]; }
won() {
  local i
  for ((i = 1; i < 7; i += 3)); do three "$i" $((i + 1)) $((i + 2)) && return 0; done
  for ((i = 1; i < 4; i++)); do three "$i" $((i + 3)) $((i + 6)) && return 0; done
  three 1 5 9 || three 3 5 7
}
player=X n=0 result="Not finished"
while read -r m; do
  if [[ ! $m =~ ^[1-9]$ || ${b[m]} != . ]]; then echo "Not possible: $m" >&2; continue; fi
  b[m]=$player
  n=$((n + 1))
  if won; then result="$player wins"; break; fi
  if ((n == 9)); then result=Draw; break; fi
  if [ $player = X ]; then player=O; else player=X; fi
done
printf '%s %s %s\n' "${b[@]:1}"
echo "$result"
EOF
