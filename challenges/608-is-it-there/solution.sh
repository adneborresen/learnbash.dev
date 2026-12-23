cat > ~/archive.sh <<'EOF'
#!/bin/bash
if [ ! -d ~/archive ]; then
  mkdir ~/archive
fi
if [ -f "$1" ]; then
  cp "$1" ~/archive/
  echo "Archived: $1"
else
  echo "Not a file: $1"
fi
EOF
./archive.sh "invoice 0318.txt"
./archive.sh invoices-2025
ls ~/archive
