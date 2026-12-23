cat > ~/log-report.sh <<'EOF'
#!/bin/bash
usage() {
  echo "Usage: ${0} [-d DAY] [-n NUMBER] FILE" >&2
  exit 2
}
wanted=""
limit=3
while getopts "n:d:" letter; do
  if [[ $letter == n ]]; then limit=$OPTARG
  elif [[ $letter == d ]]; then wanted=$OPTARG
  else usage; fi
done
shift "$((OPTIND - 1))"
if [ "$#" != 1 ]; then usage; fi
if ! grep -qE '^0*[1-9][0-9]*$' <<< "$limit"; then usage; fi
if ! cat -- "$1" > /dev/null 2>&1; then
  echo "I can't read the file \"$1\"." >&2
  exit 1
fi

declare -A count
total=0 errors=0
while read -r day _ level part _; do
  [[ -z $wanted || $day == "$wanted" ]] || continue
  total=$((total + 1))
  if [[ $level == ERROR ]]; then
    errors=$((errors + 1))
    count[$part]=$((${count[$part]:-0} + 1))
  fi
done < "$1"

echo "Errors: $errors of $total lines"
for part in "${!count[@]}"; do
  echo "${count[$part]} $part"
done | sort -k 2 | sort -s -k 1,1 -nr | head -n "$limit" | while read -r number part; do
  printf '%-16s %5d %5s%%\n' "$part" "$number" "$(printf '%.1f' "$(echo "scale=6; 100 * $number / $errors" | bc)")"
done
EOF
chmod 755 ~/log-report.sh
