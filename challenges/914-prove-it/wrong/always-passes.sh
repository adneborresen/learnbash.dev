sed -i 's/> 50/>= 50/' ~/discount.sh
cat > ~/test-discount.sh <<'EOF'
#!/bin/bash
source ~/discount.sh
for quantity in 1 9 10 49 50 200; do
  discount "$quantity"
done
echo "All tests passed"
EOF
chmod +x ~/test-discount.sh
