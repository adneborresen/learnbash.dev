cat > ~/sort-messages.sh <<'EOF'
#!/bin/bash
cd ~/messages || exit 1
for message in *; do
  if grep "refund" "$message" -- > /dev/null; then
    mv "$message" -- ~/refunds/
  fi
done
EOF
