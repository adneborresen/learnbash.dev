cat > ~/open-shop.sh <<'EOF'
#!/bin/bash
cd ~/website || exit 1
~/check-prices.sh > /dev/null &&
  cp ../new-prices.txt prices.txt
cp ../banners/today.txt banner.txt 2> /dev/null ||
  cp ../banners/standard.txt banner.txt
EOF
