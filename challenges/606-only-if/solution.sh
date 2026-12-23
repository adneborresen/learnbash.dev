cat > ~/door.sh <<'EOF'
#!/bin/bash
if grep "badge $1 " ~/badges.txt; then
  echo "$1" >> ~/door-log.txt
  echo "Door open."
fi
EOF
./door.sh 2041
./door.sh 2999
