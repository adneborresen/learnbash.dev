cat > ~/import.sh <<'EOF'
#!/bin/bash
# Adds a supplier's products to ~/catalogue.txt: ./import.sh lists/lund.txt
set -euo pipefail
work=$(mktemp -d)       # -d: an empty folder instead of an empty file
trap 'rm -rf "$work"' EXIT
tail -n +2 "$1" > "$work/new.txt"
~/check-prices "$work/new.txt"
sort -u ~/catalogue.txt "$work/new.txt" > "$work/all.txt"
cp "$work/all.txt" ~/catalogue.txt
echo "Imported: $1"
EOF
rm -r /tmp/tmp.*
./import.sh lists/rossi.txt
ls /tmp
./import.sh lists/lund.txt
ls /tmp
