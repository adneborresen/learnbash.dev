cat > ~/csvcol <<'EOF'
#!/bin/bash
[ $# = 2 ] && [ -r "$2" ] || { echo "Usage: ./csvcol COLUMN FILE" >&2; exit 2; }
tr -d '\r' < "$2" | awk -F , -v name="$1" 'NR == 1 { for (i = 1; i <= NF; i++) if ($i == name) c = i; next } c { print $c }'
EOF
