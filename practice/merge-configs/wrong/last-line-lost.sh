cat > ~/merge.sh <<'EOF'
#!/bin/bash
[ -f "$1" ] && [ -f "$2" ] || { echo "Usage: ./merge.sh FIRST SECOND" >&2; exit 1; }
declare -A new
order=()
while IFS= read -r line; do
  [[ $line == *=* && $line != "#"* ]] || continue
  new[${line%%=*}]=${line#*=}
  order+=("${line%%=*}")
done < "$2"
while IFS= read -r line; do
  key=${line%%=*}
  if [[ $line == *=* && $line != "#"* && -v new[$key] ]]; then
    line=$key=${new[$key]}
    unset "new[$key]"
  fi
  echo "$line"
done < "$1"
for key in "${order[@]}"; do [[ -v new[$key] ]] && echo "$key=${new[$key]}"; done
EOF
