cat > ~/tictactoe.sh <<'EOF'
#!/bin/bash
b=.........
players=(O X)
n=0
over=
while [ -z "$over" ] && read -r m; do
  case $m in
    [1-9]) [ "${b:m-1:1}" = . ] || { echo "Not possible: $m" >&2; continue; } ;;
    *) echo "Not possible: $m" >&2; continue ;;
  esac
  p=${players[++n % 2]}
  b=${b:0:m-1}$p${b:m}
  if [[ $b =~ ^(...)*$p$p$p || $b =~ $p..$p..$p || $b =~ ^$p...$p...$p$ || $b =~ ^..$p.$p.$p..$ ]]; then
    over="$p wins"
  elif [[ $b != *.* ]]; then
    over=Draw
  fi
done
sed 's/\(.\)\(.\)\(.\)/\1 \2 \3\n/g' <<< "$b" | head -n 3
echo "${over:-Not finished}"
EOF
