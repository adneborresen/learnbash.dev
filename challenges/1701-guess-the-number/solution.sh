cat > ~/guess.sh <<'EOF'
#!/bin/bash
# A game for the queue: how many marbles are in the jar?
number=$(cat ~/marbles.txt)

guesses=0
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
printf '%s\n' 50 lots 75 62 | ./guess.sh
