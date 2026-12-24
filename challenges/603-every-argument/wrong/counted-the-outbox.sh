cat > ~/send.sh <<'EOF'
#!/bin/bash
cp "$@" ~/outbox/
echo "Photos sent: $(ls ~/outbox | wc -l)"
EOF
