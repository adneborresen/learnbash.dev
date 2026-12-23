cat > ~/update-stock.sh <<'EOF'
#!/bin/bash
flock --nonblock --conflict-exit-code 75 /tmp/update-stock.lock "$HOME/import-stock"
status=$?
if [ $status -eq 75 ]; then
  echo "An import is already running." >&2
fi
exit $status
EOF
