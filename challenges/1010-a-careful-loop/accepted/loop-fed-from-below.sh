cat > ~/fix-endings.sh <<'EOF'
#!/bin/bash
count=0
while IFS= read -r -d $'\0' f; do
  mv -- "$f" "${f/%.TXT/.txt}" && (( count++ ))
done < <(find "$1" -type f -name "*.TXT" -print0)
echo "$count letters renamed"
EOF
