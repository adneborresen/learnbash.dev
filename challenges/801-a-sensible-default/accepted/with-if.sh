cat > ~/reserve.sh <<'EOF'
#!/bin/bash
product=$1
pieces=$2
days=$3
if [[ -z $pieces ]]; then
  pieces=1
fi
if [[ -z $days ]]; then
  days=7
fi
echo "Reserved: $pieces x $product, for $days days"
EOF
