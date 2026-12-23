cat > ~/wake-terminal.sh <<'EOF'
#!/bin/bash
calls=1
until ~/call-terminal.sh; do
  calls=$((calls + 1))
  if (( calls == 5 )); then
    echo "No answer after 5 calls." >&2
    exit 1
  fi
done
echo "Answered at call $calls."
EOF
