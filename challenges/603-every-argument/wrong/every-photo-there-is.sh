cat > ~/send.sh <<'EOF'
#!/bin/bash
cp ~/*.jpg ~/outbox/
echo "Photos sent: $#"
EOF
