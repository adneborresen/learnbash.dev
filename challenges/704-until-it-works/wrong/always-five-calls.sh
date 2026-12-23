cat > ~/wake-terminal.sh <<'EOF'
#!/bin/bash
for (( calls = 1; calls <= 5; calls++ )); do
  if ~/call-terminal.sh; then
    echo "Answered at call $calls."
  fi
done
EOF
