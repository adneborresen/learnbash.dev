cat > ~/open-shop.sh <<'EOF'
#!/bin/bash
if ~/check-prices.sh; then
  cp ~/new-prices.txt ~/website/prices.txt
fi
if ! cp ~/banners/today.txt ~/website/banner.txt 2> /dev/null; then
  cp ~/banners/standard.txt ~/website/banner.txt
fi
EOF
