cat > ~/label.sh <<'EOF'
#!/bin/bash
# Prints address labels: label.sh ORDER COPIES PRINTER
order=$1
copies=${2:-1}
printer=${3:-packing-table}
echo "Order $order: copies $copies, printer $printer"
EOF
./label.sh 1187
./label.sh 1187 3
./label.sh 1187 "" cellar
