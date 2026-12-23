cat > ~/reserve.sh <<'EOF'
#!/bin/bash
product=$1
pieces=${2:1}
days=${3:7}
echo "Reserved: $pieces x $product, for $days days"
EOF
