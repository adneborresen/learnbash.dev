# shellcheck shell=bash
. /usr/local/lib/learnbash/setup-lib.sh
cd "$LEARNER_HOME" || exit 1
mkdir -p share/videos share/backup share/designs/2025 share/.trash
cd share || exit 1
# The files have a size but take no space on this small machine.
truncate -s 10485760 "videos/christmas 2023.mp4"
truncate -s 1572864 "videos/new mugs.mp4"
truncate -s 1258291 videos/unboxing.mp4
truncate -s 1310720 backup/site-january.tar backup/site-december.tar
truncate -s 2097152 "designs/2025/catalogue, last version.pdf"
truncate -s 1153434 .trash/render.psd
truncate -s 1000000 backup/orders.csv
truncate -s 40960 designs/logo.svg designs/2025/cover.png
: > backup/lock
# Both sides of the 30 days.
touch -d '320 days ago' backup/site-january.tar backup/orders.csv designs/logo.svg designs/2025/cover.png
touch -d '200 days ago' "videos/christmas 2023.mp4" .trash/render.psd backup/lock
touch -d '45 days ago' videos/unboxing.mp4
touch -d '33 days ago' "designs/2025/catalogue, last version.pdf"
touch -d '27 days ago' backup/site-december.tar
touch -d '3 days ago' "videos/new mugs.mp4"
# Reading a file doesn't make it any younger.
touch -a -d yesterday backup/site-january.tar
mkdir -p "$EXPECTED"
cat > "$EXPECTED/clean-up.txt" <<'EOF'
10485760 share/videos/christmas 2023.mp4
2097152 share/designs/2025/catalogue, last version.pdf
1310720 share/backup/site-january.tar
1258291 share/videos/unboxing.mp4
1153434 share/.trash/render.psd
EOF
fix_owner
