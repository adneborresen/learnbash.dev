cat > ~/order.sh <<'EOF'
#!/bin/bash
state="is unknown"
if grep -q "^$1 " ~/shipped.txt
then state="has shipped"
elif grep -q "^$1 " ~/packing.txt
then state="is being packed"
fi
echo "Order $1 $state."
EOF
