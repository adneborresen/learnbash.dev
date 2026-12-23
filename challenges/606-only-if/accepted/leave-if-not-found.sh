cat > ~/door.sh <<'EOF'
#!/bin/bash
if ! grep -q "badge $1 " ~/badges.txt; then
  echo "Unknown badge: $1" >&2
  exit 1
fi
echo "$1" >> ~/door-log.txt
echo "Door open."
EOF
