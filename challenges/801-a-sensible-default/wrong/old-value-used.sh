cat > ~/label.sh <<'EOF'
#!/bin/bash
order=$1
copies=${2:-1}
printer=${3:-packing-table}
echo "Order $order: copies $2, printer $3"
EOF
