cat > ~/import.sh <<'EOF'
#!/bin/bash
set -euo pipefail
work=$(mktemp -d)
tail -n +2 "$1" > "$work/new.txt"
if ! ~/check-prices "$work/new.txt"; then
  rm -r "$work"
  exit 4
fi
sort -u ~/catalogue.txt "$work/new.txt" > "$work/all.txt"
cp "$work/all.txt" ~/catalogue.txt
rm -r "$work"
echo "Imported: $1"
EOF
