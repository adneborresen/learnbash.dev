cat > ~/stocktake.sh <<'EOF'
#!/bin/bash
~/count-stock.sh north &
~/count-stock.sh south &
sleep 4
total=$(( $(cat ~/north.txt) + $(cat ~/south.txt) ))
echo "Total: $total pieces"
EOF
