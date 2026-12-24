cat > ~/prepare.sh <<'EOF'
#!/bin/bash
# Prepares a computer for the packing table.
set -e
mkdir -p ~/packing/slips
grep -q "^printer=table-2$" ~/settings.conf || echo "printer=table-2" >> ~/settings.conf
cp ~/address-label.txt ~/packing/
echo "This computer is ready."
EOF
./prepare.sh
./prepare.sh
cat ~/settings.conf
