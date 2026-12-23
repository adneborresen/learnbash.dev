cat > ~/label.sh <<'EOF'
#!/bin/bash
order=$1
copies=${2:-1}
printer=$3
echo "Order $order: copies $copies, printer $printer"
EOF
