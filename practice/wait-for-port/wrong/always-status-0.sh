cat > ~/wait-for-port.sh <<'EOF'
#!/bin/bash
[ $# -eq 2 ] || { echo "Usage: ./wait-for-port.sh PORT SECONDS" >&2; exit 2; }
for ((i = 0; i <= $2; i++)); do
  if nc -z localhost "$1"; then echo "Port $1 is up."; exit; fi
  sleep 1
done
echo "Port $1 is still down after $2 seconds." >&2
EOF
