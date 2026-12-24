cat > ~/merge.sh <<'EOF'
#!/bin/bash
[ -f "$1" ] && [ -f "$2" ] || { echo "Usage: ./merge.sh FIRST SECOND" >&2; exit 1; }
cat "$1"; echo; grep -v '^#' "$2" | grep .
EOF
