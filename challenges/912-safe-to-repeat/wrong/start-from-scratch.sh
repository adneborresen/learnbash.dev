cat > ~/prepare.sh <<'EOF'
#!/bin/bash
set -e
rm -rf ~/packing
mkdir -p ~/packing/slips
grep -q "^printer=table-2$" ~/settings.conf || echo "printer=table-2" >> ~/settings.conf
cp ~/address-label.txt ~/packing/
echo "This computer is ready."
EOF
