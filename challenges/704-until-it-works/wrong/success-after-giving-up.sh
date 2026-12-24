cat > ~/wake-terminal.sh <<'EOF'
#!/bin/bash
calls=1
until ~/call-terminal.sh || (( calls == 5 )); do
  calls=$((calls + 1))
done
echo "Answered at call $calls."
EOF
