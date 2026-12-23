cat > ~/users.sh <<'EOF'
#!/bin/bash
f=${1-/etc/passwd}
[ -f "$f" ] || { echo "No file $f" >&2; exit 1; }
sort -t : -n -k 3 -- "$f" | awk -F : '$3 >= 1000 && $7 !~ /\/(nologin|false)$/ { printf "%-12s %6d  %s\n", $1, $3, $6 }'
EOF
