cat > ~/door.sh <<'EOF'
#!/bin/bash
grep "badge $1 " ~/badges.txt && { echo "$1" >> ~/door-log.txt; echo "Door open."; }
EOF
