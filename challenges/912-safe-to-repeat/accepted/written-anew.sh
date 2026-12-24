cat > ~/prepare.sh <<'EOF'
#!/bin/bash
set -e
mkdir -p ~/packing/slips
new=$(mktemp)
{ grep -v "^printer=table-2$" ~/settings.conf; echo "printer=table-2"; } > "$new"
cp "$new" ~/settings.conf
rm "$new"
cp ~/address-label.txt ~/packing/
echo "This computer is ready."
EOF
