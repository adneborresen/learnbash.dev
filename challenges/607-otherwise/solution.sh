cat > ~/order.sh <<'EOF'
#!/bin/bash
if grep "^$1 " ~/shipped.txt > /dev/null; then
  echo "Order $1 has shipped."
elif grep "^$1 " ~/packing.txt > /dev/null; then
  echo "Order $1 is being packed."
else
  echo "Order $1 is unknown."
fi
EOF
./order.sh 4711
./order.sh 4725
./order.sh 4790
