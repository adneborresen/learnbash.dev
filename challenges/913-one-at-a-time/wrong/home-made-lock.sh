cat > ~/update-stock.sh <<'EOF'
#!/bin/bash
if [ -f ~/stock.lock ]; then
  echo "Already running." >&2
  exit 1
fi
echo locked > ~/stock.lock
trap 'rm ~/stock.lock' EXIT
~/import-stock
EOF
