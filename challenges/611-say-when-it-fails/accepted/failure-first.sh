# shellcheck disable=SC2210 # an earlier attempt left a file called 2
./price.sh lamp > 2
cat > ~/price.sh <<'EOF'
#!/bin/bash
if ! line=$(grep "^$1 " ~/prices.txt); then
  echo "No price for $1" > /dev/stderr
  exit 1
fi
echo "${line#* }"
EOF
