cat > ~/unit-price.sh <<'EOF'
#!/bin/bash
awk -v price="$1" -v pieces="$2" 'BEGIN { printf "%.2f EUR each\n", price / pieces }'
EOF
