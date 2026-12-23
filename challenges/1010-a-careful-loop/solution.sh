./fix-endings.sh ~/letters
cat > ~/fix-endings.sh <<'EOF'
#!/bin/bash
# Renames every .TXT file in a folder, and in the folders below it, to .txt.
find "$1" -type f -name '*.TXT' -print0 |
  while IFS= read -r -d '' letter; do
    mv "$letter" "${letter%.TXT}.txt"
    echo "Renamed: $letter"
  done
EOF
./fix-endings.sh ~/letters
