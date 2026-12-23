./stocktake.sh
cat > ~/stocktake.sh <<'EOF'
#!/bin/bash
# Counts both warehouses at the same time and adds up the results.
~/count-stock.sh north &
north=$!
~/count-stock.sh south &
south=$!

failed=no
wait "$north" || failed=yes
wait "$south" || failed=yes
if [ $failed = yes ]; then
  echo "No total: at least one count didn't work." >&2
  exit 1
fi

total=$(( $(cat ~/north.txt) + $(cat ~/south.txt) ))
echo "Total: $total pieces"
EOF
./stocktake.sh
