cat > ~/update-stock.sh <<'EOF'
#!/bin/bash
flock -n "$(mktemp)" ~/import-stock || { echo "Already running." >&2; exit 1; }
EOF
