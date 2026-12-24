cat > ~/price.sh <<'EOF'
#!/bin/bash
line=$(grep "^$1 " ~/prices.txt)
if [[ -n $line ]]; then
  echo "$line" | cut -d " " -f 2
else
  echo "No price for $1" >&2
  exit 1
fi
EOF
./price.sh lamp > /dev/null
echo $?
./invoice.sh lamp
./invoice.sh mug
cat ~/invoice.txt
