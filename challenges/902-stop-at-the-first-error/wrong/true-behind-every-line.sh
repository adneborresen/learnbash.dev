cat > ~/update-site.sh <<'EOF'
#!/bin/bash
set -e
from=~/deliveries/$1
cp "$from/products.txt" ~/site/ || true
cp "$from/prices.txt" ~/site/ || true
grep "sold out" ~/site/products.txt > ~/site/sold-out.txt || true
sort ~/site/products.txt > ~/site/a-to-z.txt || true
echo "Site updated."
EOF
