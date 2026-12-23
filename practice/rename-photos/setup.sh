# shellcheck shell=bash
. /usr/local/lib/learnbash/setup-lib.sh
cd "$LEARNER_HOME" || exit 1
mkdir -p photos/originals
cd photos || exit 1
photo() { printf 'photo of: %s\n' "$2" > "$2"; touch -d "$1" "$2"; }
photo '2026-07-14 09:12' IMG_2041.JPG
photo '2026-07-14 09:15' 'mug (2).jpg'
photo '2026-07-14 16:40' 'blue teapot.jpg'
photo '2026-07-15 08:01' new.jpg
photo '2026-07-15 08:03' 'new 2.jpg'
photo '2026-07-09 11:30' tray.Jpg
photo '2026-07-15 12:00' prices.txt
photo '2026-07-15 12:05' logo.png
photo '2026-07-14 10:00' originals/IMG_1001.JPG
cd ..
cat > rename-photos.sh <<'EOF'
#!/bin/bash
# Usage: ./rename-photos.sh [-n] FOLDER
#   -n   only show what would be renamed
EOF
chmod 755 rename-photos.sh
fix_owner
