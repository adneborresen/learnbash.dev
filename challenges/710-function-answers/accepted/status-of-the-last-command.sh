cat > ~/freight.sh <<'EOF'
#!/bin/bash
price_to() { grep "^$1;" ~/freight.txt | cut -d ";" -f 2; }
needs_customs() { grep -q "^$1;.*;customs$" ~/freight.txt; }

echo "A pallet to $1 costs $(price_to "$1") EUR."
needs_customs "$1" && echo "Add the customs papers."
EOF
