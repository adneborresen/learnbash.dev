cat > ~/stocktake.sh <<'EOF'
#!/bin/bash
~/count-stock.sh north &
~/count-stock.sh south &
wait
total=$(( $(cat ~/north.txt) + $(cat ~/south.txt) ))
echo "Total: $total pieces"
EOF
