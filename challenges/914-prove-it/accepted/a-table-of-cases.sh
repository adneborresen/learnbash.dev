sed -i 's/> 50/>= 50/' ~/discount.sh
cat > ~/test-discount.sh <<'EOF'
#!/bin/bash
set -euo pipefail
. "$HOME/discount.sh"
declare -A cases=([1]=0 [9]=0 [10]=5 [49]=5 [50]=10 [200]=10)
wrong=0
for quantity in "${!cases[@]}"; do
  result=$(discount "$quantity")
  if [ "$result" != "${cases[$quantity]}" ]; then
    printf 'FAILED: %s pieces give %s percent\n' "$quantity" "$result" >&2
    wrong=$((wrong + 1))
  fi
done
[ "$wrong" -eq 0 ] || exit 1
echo "All tests passed."
EOF
chmod 755 ~/test-discount.sh
