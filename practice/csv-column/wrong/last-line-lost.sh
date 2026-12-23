cat > ~/csvcol <<'EOF'
#!/bin/bash
[ $# = 2 ] && [ -r "$2" ] || { echo "Usage: ./csvcol COLUMN FILE" >&2; exit 2; }
IFS=, read -r -a names < <(tr -d '\r' < "$2")
for i in "${!names[@]}"; do [ "${names[i]}" = "$1" ] && found=$i; done
[ -n "$found" ] || { echo "No column $1" >&2; exit 1; }
tr -d '\r' < "$2" | tail -n +2 | while IFS=, read -r -a row; do echo "${row[found]}"; done
EOF
