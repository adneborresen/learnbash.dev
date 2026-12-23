cat > ~/csvcol <<'EOF'
#!/bin/bash
[ $# = 2 ] && [ -r "$2" ] || { echo "Usage: ./csvcol COLUMN FILE" >&2; exit 2; }
n=$(head -n 1 "$2" | tr , '\n' | grep -n -m 1 -xF -- "$1" | cut -d : -f 1)
[ -n "$n" ] || { echo "No column $1" >&2; exit 1; }
tail -n +2 "$2" | cut -d , -f "$n"
EOF
