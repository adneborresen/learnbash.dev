sed -i 's/> 50/> 49/' ~/discount.sh
cat > ~/test-discount.sh <<'EOF'
#!/bin/bash
cd ~ || exit 1
source ./discount.sh
while read -r quantity expected; do
  [ "$(discount "$quantity")" = "$expected" ] || { echo "Wrong for $quantity" >&2; exit 1; }
done <<END
1 0
9 0
10 5
49 5
50 10
200 10
END
echo "All tests passed"
EOF
chmod +x ~/test-discount.sh
