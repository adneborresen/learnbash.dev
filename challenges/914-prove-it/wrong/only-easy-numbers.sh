sed -i 's/> 50/>= 50/' ~/discount.sh
cat > ~/test-discount.sh <<'EOF'
#!/bin/bash
source ~/discount.sh
failed=0
if [[ $(discount 1) != 0 ]]; then echo "1 is wrong" >&2; failed=1; fi
if [[ $(discount 20) != 5 ]]; then echo "20 is wrong" >&2; failed=1; fi
if [[ $(discount 200) != 10 ]]; then echo "200 is wrong" >&2; failed=1; fi
if (( failed )); then exit 1; fi
echo "All tests passed"
EOF
chmod +x ~/test-discount.sh
