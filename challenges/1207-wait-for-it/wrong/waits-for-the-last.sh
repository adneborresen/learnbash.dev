cat > ~/stocktake.sh <<'EOF'
#!/bin/bash
~/count-stock.sh north &
~/count-stock.sh south &
wait $! || { echo "failed" >&2; exit 1; }
total=$(( $(cat ~/north.txt) + $(cat ~/south.txt) ))
echo "Total: $total pieces"
EOF
