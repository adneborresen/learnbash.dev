cat > ~/reserve.sh <<'EOF'
#!/bin/bash
product=$1 pieces=$2 days=$3
: "${pieces:=1}" "${days:=7}"
echo "Reserved: $pieces x $product, for $days days"
EOF
