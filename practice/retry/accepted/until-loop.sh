cat > ~/retry <<'EOF'
#!/bin/bash
case $1 in "" | *[!0-9]* | 0) echo "How many times?" >&2; exit 2 ;; esac
max=$1; shift
[ $# -gt 0 ] || { echo "Which command?" >&2; exit 2; }
command=("$@")
n=0
until "${command[@]}"; do
  code=$?
  n=$((n + 1))
  echo "failed $n of $max" >&2
  [ "$n" -lt "$max" ] || exit "$code"
  sleep $((2 ** (n - 1)))
done
EOF
