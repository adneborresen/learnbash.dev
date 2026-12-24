cat > ~/users.sh <<'EOF'
#!/bin/bash
file=${1:-/etc/passwd}
[ -r "$file" ] || { echo "Cannot read $file" >&2; exit 1; }
grep -v -e nologin -e /bin/false "$file" | awk -F : '$3 >= 1000 { print $1, $3, $6 }' | sort -k 2n
EOF
