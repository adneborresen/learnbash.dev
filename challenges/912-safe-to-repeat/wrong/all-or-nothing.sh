cat > ~/prepare.sh <<'EOF'
#!/bin/bash
set -e
if [ ! -d ~/packing ]; then
  mkdir ~/packing
  mkdir ~/packing/slips
  echo "printer=table-2" >> ~/settings.conf
  cp ~/address-label.txt ~/packing/
fi
echo "This computer is ready."
EOF
