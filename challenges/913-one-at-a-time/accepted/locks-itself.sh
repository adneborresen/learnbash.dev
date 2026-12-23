cat > ~/update-stock.sh <<'EOF'
#!/bin/bash
# The script itself is the lock file: it starts itself again under flock.
if [ "${LOCKED-}" != yes ]; then
  LOCKED=yes flock -n "$0" "$0" && exit
  echo "Another import is still running." >&2
  exit 1
fi
~/import-stock
EOF
