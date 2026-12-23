cat > ~/guess.sh <<'EOF'
#!/bin/bash
number=$(cat ~/marbles.txt)
guesses=0
while (( guesses <= 7 )); do
  read -r -p "How many marbles are in the jar? " guess || exit 1
  if ! grep -qE '^[0-9]+$' <<< "$guess"; then
    echo "Please type a whole number"
    continue
  fi
  guesses=$((guesses + 1))
  if [ "$guess" -eq "$number" ]; then
    echo "Correct! Guesses: $guesses"
    exit 0
  elif [ "$guess" -lt "$number" ]; then
    echo "Too low"
  else
    echo "Too high"
  fi
done
echo "Out of guesses. There are $number marbles."
exit 1
EOF
chmod +x ~/guess.sh
