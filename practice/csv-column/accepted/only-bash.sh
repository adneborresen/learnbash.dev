cat > ~/csvcol <<'EOF'
#!/bin/bash
die() { printf '%s\n' "$2" >&2; exit "$1"; }
[[ $# -eq 2 ]] || die 2 "Two arguments, please: a column and a file"
mapfile -t rows < "$2" || die 2 "$2: not readable"
rows=("${rows[@]%$'\r'}")
[[ -f $2 ]] || die 2 "$2: no such file"
IFS=, read -ra fields <<< "${rows[0]}"
for i in "${!fields[@]}"; do
  [[ ${fields[i]} == "$1" ]] || continue
  for row in "${rows[@]:1}"; do
    IFS=, read -ra values <<< "$row"
    printf '%s\n' "${values[i]}"
  done
  exit 0
done
die 1 "There is no column called $1"
EOF
