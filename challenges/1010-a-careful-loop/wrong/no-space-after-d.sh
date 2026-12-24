cat > ~/fix-endings.sh <<'EOF'
#!/bin/bash
find "$1" -type f -name '*.TXT' -print0 |
  while IFS= read -r -d'' letter; do
    mv "$letter" "${letter%.TXT}.txt"
  done
EOF
