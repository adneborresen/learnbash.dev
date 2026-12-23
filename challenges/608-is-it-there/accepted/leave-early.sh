cat > ~/archive.sh <<'EOF'
#!/bin/bash
if [[ ! -f $1 ]]; then
  echo "Not a file: $1"
  exit 1
fi
mkdir -p ~/archive
cp "$1" ~/archive && echo "Archived: $1"
EOF
