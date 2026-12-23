cat > ~/wait-for-port.sh <<'EOF'
#!/bin/bash
[ $# -eq 2 ] || { echo "Usage: ./wait-for-port.sh PORT SECONDS" >&2; exit 2; }
sleep "$2"
if nc -z localhost "$1"; then
  echo "Port $1 is up."
else
  echo "Port $1 is still down after $2 seconds." >&2
  exit 1
fi
EOF
