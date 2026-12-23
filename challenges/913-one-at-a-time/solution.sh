./press-twice.sh
cat > ~/update-stock.sh <<'EOF'
#!/bin/bash
# Runs when somebody presses "Update stock" on the warehouse screen.
flock -n ~/stock.lock ~/import-stock || {
  echo "Not imported. Is another import still running?" >&2
  exit 1
}
EOF
./press-twice.sh
