cat > ~/keep <<'EOF'
#!/bin/bash
[ -f "$1" ] || { echo "Usage: ./keep FILE" >&2; exit 1; }
set -o noclobber
copy="$1.$(date +%Y-%m-%d)"
cat -- "$1" > "$copy" && echo "$copy"
EOF
