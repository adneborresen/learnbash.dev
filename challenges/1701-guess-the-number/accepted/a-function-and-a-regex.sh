cat > ~/guess.sh <<'EOF'
#!/bin/bash
set -u
marbles=$(<~/marbles.txt)

# ask: reads lines until one of them is a number, and puts it into $guess.
ask() {
  while true; do
    printf 'Your guess: '
    IFS= read -r guess || { echo; echo "Bye"; exit 1; }
    [[ $guess =~ ^[0-9]+$ ]] && break
    echo "Please type a whole number"
  done
  guess=$((10#$guess))
}

for (( n = 1; n <= 7; n++ )); do
  ask
  if (( guess == marbles )); then echo "Correct! Guesses: $n"; exit; fi
  (( guess < marbles )) && echo "Too low" || echo "Too high"
done
echo "Out of guesses. There are $marbles marbles."
exit 1
EOF
chmod 755 ~/guess.sh
