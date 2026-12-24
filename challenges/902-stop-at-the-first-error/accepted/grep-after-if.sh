cat > ~/update-site.sh <<'EOF'
#!/bin/bash
set -e
from=~/deliveries/$1
cp "$from/products.txt" ~/site/
cp "$from/prices.txt" ~/site/
if ! grep "sold out" ~/site/products.txt > ~/site/sold-out.txt; then
  echo "Nothing is sold out." >&2
fi
sort ~/site/products.txt > ~/site/a-to-z.txt
echo "Site updated."
EOF
