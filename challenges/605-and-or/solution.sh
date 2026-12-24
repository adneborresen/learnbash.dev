cat > ~/open-shop.sh <<'EOF'
#!/bin/bash

# New prices
~/check-prices.sh && cp ~/new-prices.txt ~/website/prices.txt

# Banner at the top of the website
cp ~/banners/today.txt ~/website/banner.txt || cp ~/banners/standard.txt ~/website/banner.txt
EOF
./open-shop.sh
cat ~/website/*
