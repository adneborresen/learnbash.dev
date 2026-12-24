cat > ~/wait-for-port.sh <<'EOF'
#!/bin/bash
[ -n "$2" ] || { echo "Two arguments: port and seconds" >&2; exit 2; }
end=$(($(date +%s) + $2))
while ! ss -ltnH | awk '{ print $4 }' | grep -q ":$1\$"; do
  [ "$(date +%s)" -lt "$end" ] || { echo "Port $1 is still down after $2 seconds." >&2; exit 1; }
  sleep 0.5
done
echo "Port $1 is up."
EOF
