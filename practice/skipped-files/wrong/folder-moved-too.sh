cat > ~/archive-invoices.sh <<'EOF'
#!/bin/bash
shopt -s nullglob
files=(~/inbox/*.pdf)
[ "${#files[@]}" -eq 0 ] || mv "${files[@]}" ~/archive/
echo "Archived: ${#files[@]}"
EOF
