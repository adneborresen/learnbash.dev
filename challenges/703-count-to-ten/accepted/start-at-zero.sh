cat > ~/box-labels.sh <<'EOF'
#!/bin/bash
order=$1
boxes=$2
for ((i=0; i<boxes; i++)); do
  echo "Order $order, box $((i + 1)) of $boxes"
done
EOF
