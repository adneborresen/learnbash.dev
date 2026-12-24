cat > ~/merge.sh <<'EOF'
#!/bin/bash
[ -f "$1" ] && [ -f "$2" ] || { echo "Usage: ./merge.sh FIRST SECOND" >&2; exit 1; }
result=$(cat "$1")
while read -r line || [ -n "$line" ]; do
  [[ $line == *=* && $line != "#"* ]] || continue
  name=${line%%=*}
  if grep -q "^$name=" <<< "$result"; then
    result=$(sed "s|^$name=.*|$line|" <<< "$result")
  else
    result+=$'\n'$line
  fi
done < "$2"
echo "$result"
EOF
