cat > ~/wait-for-port.sh <<'EOF'
#!/bin/bash
[ $# -eq 2 ] || { echo "Usage: ./wait-for-port.sh PORT SECONDS" >&2; exit 2; }
SECONDS=0
until (: < "/dev/tcp/localhost/$1"); do
  if ((SECONDS >= $2)); then echo "Port $1 is still down after $2 seconds." >&2; exit 1; fi
  sleep 1
done
echo "Port $1 is up."
EOF
