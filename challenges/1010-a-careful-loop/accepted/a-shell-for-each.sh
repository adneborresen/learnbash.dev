cat > ~/fix-endings.sh <<'EOF'
#!/bin/bash
find "$1" -type f -name '*.TXT' -exec bash -c 'mv "$1" "${1%.TXT}.txt"' _ {} \;
EOF
