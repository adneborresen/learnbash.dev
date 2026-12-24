cat > ~/disk-alarm.sh <<'EOF'
#!/bin/bash
[ -n "$2" ] || { echo "Usage: $0 LIMIT FOLDER" >&2; exit 2; }
percent=$(df -P "$2" 2> /dev/null | awk 'NR == 2 { print $5 + 0 }')
if [ -z "$percent" ]; then
  echo "$2: no such folder" >&2
  exit 2
elif [ "$percent" -gt "$1" ]; then
  echo "$2: $percent % used, more than $1 %" >&2
  exit 1
fi
exit 0
EOF
(echo "MAILTO=learner"; echo "0,15,30,45 * * * * ./disk-alarm.sh 80 /srv/photos") > jobs.txt
crontab jobs.txt
