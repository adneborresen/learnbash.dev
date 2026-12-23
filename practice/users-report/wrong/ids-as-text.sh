cat > ~/users.sh <<'EOF'
#!/bin/bash
file=${1:-/etc/passwd}
[ -r "$file" ] || { echo "Cannot read $file" >&2; exit 1; }
awk -F : '$3 >= 1000 && $7 !~ /(nologin|false)$/ { print $1, $3, $6 }' "$file" | sort -k 2
EOF
