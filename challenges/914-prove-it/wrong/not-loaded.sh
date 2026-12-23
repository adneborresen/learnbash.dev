sed -i 's/> 50/>= 50/' ~/discount.sh
cat > ~/test-discount.sh <<'EOF'
#!/bin/bash
bash ~/discount.sh
check() {
  [[ $(discount "$1") == "$2" ]] || { echo "$1 is wrong" >&2; exit 1; }
}
check 1 0; check 9 0; check 10 5; check 49 5; check 50 10; check 200 10
echo "All tests passed"
EOF
chmod +x ~/test-discount.sh
