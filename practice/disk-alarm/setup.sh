# shellcheck shell=bash
. /usr/local/lib/learnbash/setup-lib.sh
# Two small disks of their own: one nearly full, one with lots of space.
mkdir -p /srv/photos /srv/backup
mount -t tmpfs -o size=1000k,mode=755 photos /srv/photos
mount -t tmpfs -o size=1000k,mode=755 backup /srv/backup
mkdir -p /srv/photos/2026/{10,11,12} /srv/backup/daily
fill() { head -c "$1" /dev/zero > "$2"; } # fill BYTES FILE
fill 240000 /srv/photos/2026/10/kettle.raw
fill 230000 /srv/photos/2026/10/teapot.raw
fill 250000 /srv/photos/2026/11/tray.raw
fill 200000 /srv/photos/2026/12/scarf.raw
fill 180000 /srv/backup/daily/monday.tar.gz
fill 180000 /srv/backup/daily/tuesday.tar.gz
cd "$LEARNER_HOME" || exit 1
mkdir .cache # crontab keeps a backup of the previous version there, and complains if it can't
cat > disk-alarm.sh <<'EOF'
#!/bin/bash
# Usage: ./disk-alarm.sh LIMIT FOLDER
# Exit status: 0 below or at the limit, 1 above it, 2 if something is wrong
EOF
chmod 755 disk-alarm.sh
fix_owner
