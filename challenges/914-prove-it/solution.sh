cat > ~/test-discount.sh <<'EOF'
#!/bin/bash
# Tests the function in ~/discount.sh
source ~/discount.sh

failed=0
# check QUANTITY EXPECTED
check() {
  local result
  result=$(discount "$1")
  if [[ $result != "$2" ]]; then
    echo "$1 pieces: expected $2, got $result" >&2
    failed=1
  fi
}

check 1 0
check 9 0
check 10 5
check 49 5
check 50 10
check 200 10

if (( failed )); then
  exit 1
fi
echo "All tests passed"
EOF
chmod +x ~/test-discount.sh
./test-discount.sh
cat > ~/discount.sh <<'EOF'
# Used by the web shop and the till.
# discount QUANTITY: prints the discount in percent.
discount() {
  if (( $1 >= 50 )); then
    echo 10
  elif (( $1 >= 10 )); then
    echo 5
  else
    echo 0
  fi
}
EOF
./test-discount.sh
