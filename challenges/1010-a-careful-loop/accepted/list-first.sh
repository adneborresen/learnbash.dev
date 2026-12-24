cat > ~/fix-endings.sh <<'EOF'
#!/bin/bash
mapfile -d '' -t letters < <(find "$1" -name '*.TXT' -type f -print0)
for letter in "${letters[@]}"; do
  mv "$letter" "${letter%TXT}txt"
done
EOF
