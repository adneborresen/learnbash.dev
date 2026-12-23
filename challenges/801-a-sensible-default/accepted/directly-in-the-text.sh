cat > ~/label.sh <<'EOF'
#!/bin/bash
echo "Order $1: copies ${2:-1}, printer ${3:-packing-table}"
EOF
