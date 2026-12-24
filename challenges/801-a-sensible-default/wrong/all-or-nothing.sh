cat > ~/reserve.sh <<'EOF'
#!/bin/bash
product=$1
pieces=$2
days=$3
if (( $# < 3 )); then
  pieces=1
  days=7
fi
echo "Reserved: $pieces x $product, for $days days"
EOF
