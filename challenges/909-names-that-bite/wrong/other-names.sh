cat > ~/sort-messages.sh <<'EOF'
#!/bin/bash
cd ~/messages || exit 1
for message in ./*; do
  if grep "refund" "$message" > /dev/null; then
    name=${message#./}
    mv "$message" ~/refunds/"${name#-}"
  fi
done
EOF
