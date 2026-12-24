cat > ~/disk-alarm.sh <<'EOF'
#!/bin/bash
# Usage: ./disk-alarm.sh LIMIT FOLDER
# Exit status: 0 below or at the limit, 1 above it, 2 if something is wrong
limit=$1
folder=$2
if [ $# -ne 2 ] || [ ! -d "$folder" ]; then
  echo "Usage: ./disk-alarm.sh LIMIT FOLDER   (the folder must exist)" >&2
  exit 2
fi

used=$(df --output=pcent "$folder" | tail -n 1 | tr -dc 0-9)
if ((used > limit)); then
  echo "Warning: $folder is $used% full (limit: $limit%)" >&2
  exit 1
fi
EOF
./disk-alarm.sh 80 /srv/photos
./disk-alarm.sh 80 /srv/backup
echo '*/15 * * * * /home/learner/disk-alarm.sh 80 /srv/photos' | crontab -
crontab -l
