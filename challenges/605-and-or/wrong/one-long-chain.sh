cat > ~/open-shop.sh <<'EOF'
#!/bin/bash
~/check-prices.sh && cp ~/new-prices.txt ~/website/prices.txt || cp ~/banners/today.txt ~/website/banner.txt || cp ~/banners/standard.txt ~/website/banner.txt
EOF
