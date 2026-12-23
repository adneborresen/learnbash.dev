cat > ~/sort-messages.sh <<'EOF'
#!/bin/bash
for message in ~/messages/*; do
  grep -q refund "$message" && mv "$message" ~/refunds
done
exit 0
EOF
