cat > ~/update-stock.sh <<'EOF'
#!/bin/bash
flock ~/stock.lock ~/import-stock || { echo "Already running." >&2; exit 1; }
EOF
