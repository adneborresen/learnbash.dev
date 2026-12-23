cat > ~/send.sh <<'EOF'
#!/bin/bash
cp "$1" "$2" "$3" ~/outbox/
echo "Photos sent: 3"
EOF
