cat > ~/disk-alarm.sh <<'EOF'
#!/bin/bash
used=$(df --output=pcent "$2" | tail -n 1 | tr -dc 0-9)
if ((used > $1)); then echo "Warning: $2 is $used% full" >&2; exit 1; fi
EOF
echo '*/15 * * * * ~/disk-alarm.sh 80 /srv/photos' | crontab -
