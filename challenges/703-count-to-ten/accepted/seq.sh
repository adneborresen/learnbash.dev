cat > ~/box-labels.sh <<'EOF'
#!/bin/bash
for box in $(seq "$2")
do echo "Order $1, box $box of $2"
done
EOF
