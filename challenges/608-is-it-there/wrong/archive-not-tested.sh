cat > ~/archive.sh <<'EOF'
#!/bin/bash
if [ -f "$1" ]; then
  cp "$1" ~/archive
  echo "Archived: $1"
else
  echo "Not a file: $1"
fi
EOF
