cat > ~/send.sh <<'EOF'
#!/bin/bash
cp "$1" ~/outbox/
echo "Photos sent: $#"
EOF
