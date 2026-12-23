cat > ~/shop.sh <<'EOF'
#!/bin/bash
file=~/website/state.txt
if [[ $1 == open ]]; then
  echo "open" > "$file"
  echo "The shop is open."
elif [[ $1 == close || $1 == closed ]]; then
  echo "closed" > "$file"
  echo "The shop is closed."
elif [[ $1 == state ]]; then
  cat "$file"
else
  echo "Unknown command: $1" >&2
  exit 1
fi
EOF
