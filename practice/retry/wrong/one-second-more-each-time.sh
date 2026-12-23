cat > ~/retry <<'EOF'
#!/bin/bash
[[ $1 =~ ^[1-9][0-9]*$ && $# -ge 2 ]] || { echo "Usage: ./retry TIMES COMMAND" >&2; exit 2; }
times=$1
shift
for ((i = 1; i <= times; i++)); do
  "$@" && exit 0
  status=$?
  echo "Attempt $i failed" >&2
  ((i == times)) || sleep "$i"
done
exit "$status"
EOF
