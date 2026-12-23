# shellcheck shell=bash
. /usr/local/lib/learnbash/setup-lib.sh
cd "$LEARNER_HOME" || exit 1
mkdir -p share/videos share/backup share/designs/2025 share/.trash
# Size in bytes, days since the last change, name. The files have a size but
# take no space on this small machine.
while read -r size days name; do
  truncate -s "$size" "share/$name"
  touch -d "$days days ago" "share/$name"
done <<'EOF'
10485760 200 videos/christmas 2023.mp4
1572864 3 videos/new mugs.mp4
1258291 45 videos/unboxing.mp4
1310720 320 backup/site-january.tar
1310720 27 backup/site-december.tar
1000000 400 backup/orders.csv
2097152 33 designs/2025/catalogue, last version.pdf
524288 90 designs/2025/cover.png
40960 500 designs/logo.svg
1153434 100 .trash/render.psd
0 60 backup/lock
EOF
# Reading a file doesn't make it any younger.
touch -a -d yesterday share/backup/site-january.tar
mkdir -p "$EXPECTED"
cat > "$EXPECTED/clean-up.txt" <<'EOF'
10485760 share/videos/christmas 2023.mp4
2097152 share/designs/2025/catalogue, last version.pdf
1310720 share/backup/site-january.tar
1258291 share/videos/unboxing.mp4
1153434 share/.trash/render.psd
EOF
fix_owner
