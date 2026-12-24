cat > ~/stocktake.sh <<'EOF'
#!/bin/bash
pids=()
for warehouse in north south; do
  ~/count-stock.sh "$warehouse" &
  pids+=("$!")
done
for pid in "${pids[@]}"; do
  wait "$pid" || { echo "Process $pid has failed." >&2; exit 1; }
done
echo "Total: $(cat ~/north.txt ~/south.txt | paste -sd + | bc) pieces"
EOF
