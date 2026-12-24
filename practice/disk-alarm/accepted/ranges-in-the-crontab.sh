cat > ~/disk-alarm.sh <<'EOF'
#!/bin/bash
[ $# -eq 2 ] && [ -d "$2" ] || { echo "Usage: ./disk-alarm.sh LIMIT FOLDER" >&2; exit 2; }
read -r _ _ _ _ used _ < <(df "$2" | tail -n 1)
[ "${used%\%}" -gt "$1" ] || exit 0
echo "$2: $used" >&2
exit 1
EOF
echo '0-59/15 0-23 * * 1-7 cd && bash disk-alarm.sh 80 /srv/photos > /dev/null' | crontab -
