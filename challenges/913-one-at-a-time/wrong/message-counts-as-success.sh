cat > ~/update-stock.sh <<'EOF'
#!/bin/bash
flock -n ~/stock.lock ~/import-stock || echo "Already running." >&2
EOF
