cat > ~/prepare.sh <<'EOF'
#!/bin/bash
set -e
line="printer=table-2"
mkdir -p "$HOME/packing" "$HOME/packing/slips"
if ! grep -qxF "$line" "$HOME/settings.conf"; then echo "$line" >> "$HOME/settings.conf"; fi
cp "$HOME/address-label.txt" "$HOME/packing"
echo "This computer is ready."
EOF
