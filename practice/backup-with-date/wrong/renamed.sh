cat > ~/keep <<'EOF'
#!/bin/bash
copy=$1.$(date +%F)
[ -f "$1" ] || { echo "No such file: $1" >&2; exit 1; }
[ ! -e "$copy" ] || { echo "Already there: $copy" >&2; exit 1; }
mv "$1" "$copy" && echo "$copy"
EOF
