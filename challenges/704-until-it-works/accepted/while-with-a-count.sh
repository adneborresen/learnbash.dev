cat > ~/wake-terminal.sh <<'EOF'
#!/bin/bash
n=0
while (( n < 5 )); do
  n=$((n + 1))
  if ~/call-terminal.sh; then
    echo "Answered at call $n."
    exit 0
  fi
  sleep 1
done
echo "No answer after 5 calls." >&2
exit 1
EOF
