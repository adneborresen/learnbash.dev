cat > ~/sort-messages.sh <<'EOF'
#!/bin/bash
# Moves every message about a refund to ~/refunds.
cd ~/messages || exit 1
for message in ./*; do
  if grep "refund" "$message" > /dev/null; then
    mv "$message" ~/refunds/
  fi
done
EOF
./sort-messages.sh
ls ~/messages ~/refunds
