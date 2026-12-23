cat > ~/update-site.sh <<'EOF'
#!/bin/bash
set -o errexit
from="$HOME/deliveries/$1"
cp "$from/products.txt" "$from/prices.txt" ~/site/
grep "sold out" ~/site/products.txt > ~/site/sold-out.txt || [ $? -eq 1 ]
sort ~/site/products.txt > ~/site/a-to-z.txt
echo "Site updated."
EOF
