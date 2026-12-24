cat > ~/order.sh <<'EOF'
#!/bin/bash
if grep "^$1 " ~/shipped.txt > /dev/null; then
  echo "Order $1 has shipped."
elif grep "^$1 " ~/packing.txt > /dev/null; then
  echo "Order $1 is being packed."
fi
EOF
