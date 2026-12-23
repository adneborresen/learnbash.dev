cat > ~/stock-list.sh <<'EOF'
#!/bin/bash
awk 'BEGIN { printf "%-20s %5s\n", "Product", "Stock" }
     { n = $1; sub(/^[0-9]+ /, ""); printf "%-20s %5d\n", $0, n }' ~/stock.txt
EOF
