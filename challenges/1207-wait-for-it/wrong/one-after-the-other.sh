cat > ~/stocktake.sh <<'EOF'
#!/bin/bash
~/count-stock.sh north || { echo "north failed" >&2; exit 1; }
~/count-stock.sh south || { echo "south failed" >&2; exit 1; }
total=$(( $(cat ~/north.txt) + $(cat ~/south.txt) ))
echo "Total: $total pieces"
EOF
