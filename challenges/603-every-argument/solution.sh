cat > ~/send.sh <<'EOF'
#!/bin/bash
cp "$@" ~/outbox/
echo "Photos sent: $#"
EOF
./send.sh kettle.jpg "blue mug.jpg" tray.jpg
ls ~/outbox
