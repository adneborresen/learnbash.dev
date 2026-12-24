cat > ~/import.sh <<'EOF'
#!/bin/bash
set -euo pipefail
work=$(mktemp -d)
trap "rm -rf '$work'" EXIT
tail -n +2 "$1" > "$work/new.txt"
~/check-prices "$work/new.txt"
sort -u ~/catalogue.txt "$work/new.txt" > "$work/all.txt"
cp "$work/all.txt" ~/catalogue.txt
rm -r "$work"
echo "Imported: $1"
EOF
