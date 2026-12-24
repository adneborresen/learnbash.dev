cat > ~/update-site.sh <<'EOF'
#!/bin/bash
from=~/deliveries/$1
cp "$from/products.txt" ~/site/ || exit 1
cp "$from/prices.txt" ~/site/ || exit 1
grep "sold out" ~/site/products.txt > ~/site/sold-out.txt
sort ~/site/products.txt > ~/site/a-to-z.txt || exit 1
echo "Site updated."
EOF
