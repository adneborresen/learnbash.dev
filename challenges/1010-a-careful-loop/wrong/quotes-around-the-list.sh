cat > ~/fix-endings.sh <<'EOF'
#!/bin/bash
for letter in "$(find "$1" -type f -name '*.TXT')"; do
  mv "$letter" "${letter%.TXT}.txt"
done
EOF
