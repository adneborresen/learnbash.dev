cat > ~/price.sh <<'EOF'
#!/bin/bash
status=0
line=$(grep "^$1 " ~/prices.txt)
if [[ -n $line ]]; then
  echo "$line" | cut -d " " -f 2
else
  >&2 echo "No price for $1"
  status=1
fi
exit $status
EOF
