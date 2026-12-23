cat > ~/label.sh <<'EOF'
#!/bin/bash
order=$1 copies=$2 printer=$3
: "${copies:=1}" "${printer:=packing-table}"
echo "Order $order: copies $copies, printer $printer"
EOF
