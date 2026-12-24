cat > ~/stock-report.sh <<'EOF'
#!/bin/bash
mapfile -t lines < ~/stock.txt
cents=0
status=0
missing=""
missing_count=0
for wanted in "$@"; do
  found=no
  for line in "${lines[@]}"; do
    IFS=";" read -r name number price <<< "$line"
    if [[ $name == "$wanted" ]]; then
      found=yes
      printf '%-20s %5d\n' "$name" "$number"
      cents=$((cents + number * 10#${price/./}))
    fi
  done
  if [[ $found == no ]]; then
    missing_count=$((missing_count + 1))
    missing+="- $wanted"$'\n'
    status=1
  fi
done
printf 'Total value: %d.%02d EUR\n' $((cents / 100)) $((cents % 100))
if (( missing_count > 0 )); then
  printf 'Not in the list: %d\n%s' "$missing_count" "$missing"
fi
exit "$status"
EOF
chmod u+x ~/stock-report.sh
