cat > ~/reserve.sh <<'EOF'
#!/bin/bash
# Prints the slip for something put aside: reserve.sh PRODUCT PIECES DAYS
product=$1
pieces=${2:-1}
days=${3:-7}
echo "Reserved: $pieces x $product, for $days days"
EOF
./reserve.sh lamp
./reserve.sh lamp 2
./reserve.sh lamp "" 14
