cat > ~/top-words.sh <<'EOF'
#!/bin/bash
[ "$1" -ge 1 ] 2> /dev/null || { echo "How many words?" >&2; exit 1; }
number=$1
shift
[ $# -gt 0 ] || set -- /dev/stdin
declare -A count
for file in "$@"; do
  [ -r "$file" ] || { echo "No such file: $file" >&2; exit 1; }
  while read -r word; do
    [ -n "$word" ] && ((count[$word]++))
  done < <(tr -cs 'A-Za-z' '\n' < "$file" | tr A-Z a-z; echo)
done
for word in "${!count[@]}"; do printf '%s\t%s\n' "${count[$word]}" "$word"; done |
  sort -k1,1nr -k2 | head -n "$number"
EOF
