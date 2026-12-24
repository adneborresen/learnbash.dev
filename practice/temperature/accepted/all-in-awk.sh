cat > ~/convert <<'EOF'
#!/bin/bash
if [[ $1 =~ ^(-?[0-9]+\.?[0-9]*)([CcFf])$ ]]; then
  awk -v n="${BASH_REMATCH[1]}" -v unit="${BASH_REMATCH[2]^}" 'BEGIN {
    if (unit == "C") printf "%.1fF\n", n * 9 / 5 + 32
    else printf "%.1fC\n", (n - 32) * 5 / 9
  }'
else
  echo "I don't understand: $1" >&2
  exit 1
fi
EOF
