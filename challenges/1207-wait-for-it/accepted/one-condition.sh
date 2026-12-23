cat > ~/stocktake.sh <<'EOF'
#!/bin/bash
~/count-stock.sh south & south=$!
~/count-stock.sh north & north=$!
if wait $north && wait $south; then
  echo "Total: $(($(<~/north.txt) + $(<~/south.txt))) pieces"
else
  echo "A warehouse didn't answer" >&2
  exit 1
fi
EOF
