cat > ~/csvcol <<'EOF'
#!/bin/bash
# In a pattern, the dot in "list.price" also fits a space.
[ $# = 2 ] && [ -r "$2" ] || { echo "Usage: ./csvcol COLUMN FILE" >&2; exit 2; }
n=$(head -n 1 "$2" | tr -d '\r' | tr , '\n' | grep -nx "$1" | cut -d : -f 1)
[ -n "$n" ] || { echo "No column $1" >&2; exit 1; }
tail -n +2 "$2" | tr -d '\r' | cut -d , -f "$n"
EOF
