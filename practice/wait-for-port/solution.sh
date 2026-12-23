cat > ~/wait-for-port.sh <<'EOF'
#!/bin/bash
# Usage: ./wait-for-port.sh PORT SECONDS
if [ $# -ne 2 ]; then
  echo "Usage: ./wait-for-port.sh PORT SECONDS" >&2
  exit 2
fi
port=$1
limit=$2

SECONDS=0
until nc -z localhost "$port" 2> /dev/null; do
  if ((SECONDS >= limit)); then
    echo "Port $port is still down after $limit seconds." >&2
    exit 1
  fi
  sleep 1
done
echo "Port $port is up."
EOF
./start-shop.sh &
./wait-for-port.sh 8080 20
./wait-for-port.sh 8081 2
kill %1
