cat > ~/stocktake.sh <<'EOF'
#!/bin/bash
~/count-stock.sh north &
north=$!
~/count-stock.sh south &
south=$!
if wait "$north" && wait "$south"; then
  total=$(( $(cat ~/north.txt) + $(cat ~/south.txt) ))
echo "Total: $total pieces"
else
  echo "A count has failed." >&2
fi
EOF
