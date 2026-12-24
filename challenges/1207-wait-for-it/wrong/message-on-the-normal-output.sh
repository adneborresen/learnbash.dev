cat > ~/stocktake.sh <<'EOF'
#!/bin/bash
~/count-stock.sh north &
north=$!
~/count-stock.sh south &
south=$!
wait "$north" || { echo "The north doesn't answer."; exit 1; }
wait "$south" || { echo "The south doesn't answer."; exit 1; }
total=$(( $(cat ~/north.txt) + $(cat ~/south.txt) ))
echo "Total: $total pieces"
EOF
