cat > ~/retry <<'EOF'
#!/bin/bash
# Usage: ./retry TIMES COMMAND [ARGUMENT...]
times=$1
if [[ ! $times =~ ^[1-9][0-9]*$ ]] || [ $# -lt 2 ]; then
  echo "Usage: ./retry TIMES COMMAND [ARGUMENT...]" >&2
  exit 2
fi
shift

pause=1
for ((attempt = 1; attempt <= times; attempt++)); do
  "$@" && exit 0
  status=$?
  echo "Attempt $attempt of $times failed (status $status)." >&2
  if ((attempt < times)); then
    sleep "$pause"
    pause=$((pause * 2))
  fi
done
exit "$status"
EOF
./retry 5 ./upload.sh "price list.csv"
./retry 2 ls /no-such-folder; echo "status $?"
