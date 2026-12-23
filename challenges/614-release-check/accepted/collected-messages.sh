cat > ~/release-check.sh <<'EOF'
#!/bin/bash
if [ -d "$1" ]; then
  report=~/problems.txt
  : > "$report"
  if [ ! -f "$1/index.html" ]; then echo "Missing: index.html" >> "$report"; fi
  if [ ! -f "$1/prices.txt" ]; then
    echo "Missing: prices.txt" >> "$report"
  else
    count=$(cat "$1/prices.txt" | wc -l)
    if [ "$count" -lt 10 ]; then echo "Too few prices: $count" >> "$report"; fi
  fi
  if ! grep '^approved$' "$1/status.txt" > /dev/null; then echo "Not approved" >> "$report"; fi
  if [ -s "$report" ]; then
    cat "$report" >&2
    exit 1
  else
    echo "Ready: $1"
  fi
else
  echo "Not a folder: $1" >&2
  exit 1
fi
EOF
chmod 755 ~/release-check.sh
