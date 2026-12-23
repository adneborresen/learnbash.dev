cat > ~/door.sh <<'EOF'
#!/bin/bash
if grep "badge $1 " ~/badges.txt > /dev/null
then
    echo "Door open."
    echo "$1" >> ~/door-log.txt
fi
EOF
