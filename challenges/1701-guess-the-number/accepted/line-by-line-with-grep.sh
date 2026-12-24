cat > ~/guess.sh <<'EOF'
#!/bin/bash
read -r number < ~/marbles.txt
count=0
echo "How many marbles are in the jar?"
while IFS= read -r line; do
  if ! grep -qE '^[0-9]+$' <<< "$line"; then
    echo "Please type a whole number" >&2
  else
    count=$((count + 1))
    if [ "$line" -gt "$number" ]; then
      echo "Too high"
    elif [ "$line" -lt "$number" ]; then
      echo "Too low"
    else
      echo "Correct! Guesses: $count"
      exit 0
    fi
    if [ "$count" -eq 7 ]; then
      echo "Out of guesses. There are $number marbles."
      break
    fi
  fi
  echo "And now?"
done
exit 1
EOF
chmod u+x ~/guess.sh
