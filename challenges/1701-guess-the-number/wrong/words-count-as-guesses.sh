cat > ~/guess.sh <<'EOF'
#!/bin/bash
number=$(cat ~/marbles.txt)
for (( guesses = 1; guesses <= 7; guesses++ )); do
  read -r -p "How many marbles are in the jar? " guess || exit 1
  case $guess in
    "" | *[!0-9]*) echo "Please type a whole number"; continue ;;
  esac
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
