cat > ~/update-stock.sh <<'EOF'
#!/bin/bash
exec 9> ~/stock.lock
if ! flock -n 9; then
  echo "Somebody is already importing the delivery." >&2
  exit 3
fi
~/import-stock
EOF
