cat > ~/label.sh <<'EOF'
#!/bin/bash
order=$1
copies=$2
printer=$3
if (( $# < 3 )); then
  copies=1
  printer=packing-table
fi
echo "Order $order: copies $copies, printer $printer"
EOF
