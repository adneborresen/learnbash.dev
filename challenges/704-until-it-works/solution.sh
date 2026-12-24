cat > ~/wake-terminal.sh <<'EOF'
#!/bin/bash
calls=1
until ~/call-terminal.sh; do
  if (( calls == 5 )); then
    echo "No answer after 5 calls." >&2
    exit 1
  fi
  calls=$((calls + 1))
done
echo "Answered at call $calls."
EOF
./wake-terminal.sh
