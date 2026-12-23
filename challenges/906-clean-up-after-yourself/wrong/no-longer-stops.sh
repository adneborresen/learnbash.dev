cat > ~/import.sh <<'EOF'
#!/bin/bash
work=$(mktemp -d)
tail -n +2 "$1" > "$work/new.txt"
~/check-prices "$work/new.txt"
sort -u ~/catalogue.txt "$work/new.txt" > "$work/all.txt"
cp "$work/all.txt" ~/catalogue.txt
rm -r "$work"
echo "Imported: $1"
EOF
