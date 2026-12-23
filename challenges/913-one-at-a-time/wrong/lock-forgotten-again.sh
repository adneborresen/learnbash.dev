cat > ~/update-stock.sh <<'EOF'
#!/bin/bash
flock -n ~/stock.lock true || { echo "Already running." >&2; exit 1; }
~/import-stock
EOF
