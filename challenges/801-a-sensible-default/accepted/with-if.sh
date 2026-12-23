cat > ~/label.sh <<'EOF'
#!/bin/bash
copies=$2
printer=$3
if [[ -z $copies ]]; then
  copies=1
fi
if [[ -z $printer ]]; then
  printer=packing-table
fi
echo "Order $1: copies $copies, printer $printer"
EOF
