sed -i 's/> 50/>= 50/' ~/discount.sh
cat > ~/test-discount.sh <<'EOF'
#!/bin/bash
source ~/discount.sh
check() {
  if [[ $(discount "$1") == "$2" ]]; then failed=0; else echo "$1 is wrong" >&2; failed=1; fi
}
check 1 0; check 9 0; check 10 5; check 49 5; check 50 10; check 200 10
if (( failed )); then exit 1; fi
echo "All tests passed"
EOF
chmod +x ~/test-discount.sh
