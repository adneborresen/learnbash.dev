cat > ~/stock-report.sh <<'EOF'
#!/bin/bash
total=0 unknown=()
for item in "$@"; do
  if line=$(grep "^$item.*" ~/stock.txt); then
    number=$(echo "$line" | head -n 1 | cut -d ";" -f 2)
    price=$(echo "$line" | head -n 1 | cut -d ";" -f 3)
    printf '%-20s %5s\n' "$item" "${number:-0}"
    total=$(bc <<< "$total + ${number:-0} * $price")
  else
    unknown+=("$item")
  fi
done
echo "Total value: $total EUR"
if [ ${#unknown[@]} -gt 0 ]; then
  echo "Not in the list: ${#unknown[@]}"
  printf -- '- %s\n' "${unknown[@]}"
  exit 1
fi
EOF
chmod u+x ~/stock-report.sh
