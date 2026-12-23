cat > ~/retry <<'EOF'
#!/bin/bash
# Waits without calling sleep once for the whole pause, and also reports what goes well.
if [ $# -lt 2 ] || ! [ "$1" -gt 0 ] 2> /dev/null; then echo "Usage: ./retry TIMES COMMAND..." >&2; exit 2; fi
left=$1 pause=1
shift
while :; do
  echo "Running $1" >&2
  if "$@"; then echo "Done" >&2; exit 0; else status=$?; fi
  echo "Failed with status $status" >&2
  ((--left > 0)) || exit "$status"
  for ((second = 0; second < pause; second++)); do sleep 1; done
  ((pause *= 2))
done
EOF
