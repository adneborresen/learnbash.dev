cat > ~/send.sh <<'EOF'
#!/bin/bash
count=$#
cp -v -t "$HOME/outbox" -- "$@"
echo "Photos sent: $count"
EOF
