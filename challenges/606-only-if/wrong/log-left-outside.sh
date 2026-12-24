cat > ~/door.sh <<'EOF'
#!/bin/bash
if grep "badge $1 " ~/badges.txt; then
  echo "Door open."
fi
echo "$1" >> ~/door-log.txt
EOF
