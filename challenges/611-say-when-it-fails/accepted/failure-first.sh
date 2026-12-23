cat > ~/price.sh <<'EOF'
#!/bin/bash
if ! line=$(grep "^$1 " ~/prices.txt); then
  echo "No price for $1" 1>&2
  exit 1
fi
echo "${line#* }"
EOF
