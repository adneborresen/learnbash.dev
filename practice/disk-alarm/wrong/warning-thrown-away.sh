cat > ~/disk-alarm.sh <<'EOF'
#!/bin/bash
[ $# -eq 2 ] && [ -d "$2" ] || { echo "Usage: ./disk-alarm.sh LIMIT FOLDER" >&2; exit 2; }
used=$(df --output=pcent "$2" | tail -n 1 | tr -dc 0-9)
if ((used > $1)); then echo "Warning: $2 is $used% full" >&2; exit 1; fi
EOF
echo '*/15 * * * * ~/disk-alarm.sh 80 /srv/photos > /dev/null 2>&1' | crontab -
