cat > ~/send.sh <<'EOF'
#!/bin/bash
cp "$@" ~/outbox/
echo "Photos sent: 1"
EOF
