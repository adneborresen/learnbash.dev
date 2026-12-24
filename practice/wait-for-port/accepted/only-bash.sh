cat > ~/wait-for-port.sh <<'EOF'
#!/bin/bash
port=$1 seconds=$2
if [ -z "$port" ] || [ -z "$seconds" ]; then
  echo "Usage: ./wait-for-port.sh PORT SECONDS" >&2
  exit 2
fi
for ((i = 0; i <= seconds; i++)); do
  ((i == 0)) || sleep 1
  if (exec 3<> "/dev/tcp/127.0.0.1/$port") 2> /dev/null; then
    echo "Port $port is up."
    exit 0
  fi
done
echo "Port $port is still down after $seconds seconds." >&2
exit 1
EOF
