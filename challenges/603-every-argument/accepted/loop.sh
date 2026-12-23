cat > ~/send.sh <<'EOF'
#!/bin/bash
for photo in "$@"; do
  cp "$photo" ~/outbox/ && echo "$photo"
done
echo Photos sent: $#
EOF
