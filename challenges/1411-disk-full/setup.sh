# shellcheck shell=bash
. /usr/local/lib/learnbash/setup-lib.sh
mkdir -p /srv/shop /srv/archive
mount -t tmpfs -o size=1500K,mode=755 /dev/vdb1 /srv/shop
mount -t tmpfs -o size=3M,mode=755 /dev/vdc1 /srv/archive
mkdir -p /srv/shop/{orders,scans/{2025,2026},thumbnails} /srv/archive/scans/2024
cd /srv/shop || exit 1

cat > README.txt <<'EOF'
WHAT IS ON THIS DISK                                     Selam, January 2026

orders/      The open orders. Needed all day.

scans/       Invoices and delivery notes, a folder for each year. By law we have
             to keep them for ten years. The bookkeeping program reads all of
             them, and looks for them here.
             When a year is finished, its scans can move to the other disk,
             /srv/archive. I did that with 2024, and the program is still happy.
             At the end of each year I make a SHA256SUMS in its folder.

thumbnails/  Small pictures for the website. It makes them again when they are
             missing, so they can always go.
EOF

# Lines of spaces instead of real scans: only their size matters. One awk writes them all.
awk 'BEGIN {
  srand(1411)
  split("invoice delivery-note", kind, " ")
  split("/srv/archive/scans/2024 scans/2025 scans/2026", folder, " ")
  split("10 36 17", many, " ")
  for (f = 1; f <= 3; f++)
    for (i = 1; i <= many[f]; i++) {
      name = sprintf("%04d-%s.txt", i, kind[1 + int(rand() * 2)])
      printf "Scan %s\n%*s\n", name, 15000 + int(rand() * 6000), "" > (folder[f] "/" name)
    }
  for (i = 1; i <= 8; i++) printf "order %d\n%5000s\n", 9100 + i, "" > ("orders/" 9100 + i ".txt")
  for (i = 1; i <= 12; i++) printf "%19000s", "" > (sprintf("thumbnails/%03d.png", i))
}'
ln -s /srv/archive/scans/2024 scans/2024
sha256sum orders/* scans/202[456]/* > /run/learnbash/needed.sha256
awk '{ split($2, part, "/") }
  part[2] == 2024 || part[2] == 2025 { print $1 "  " part[3] > ("scans/" part[2] "/SHA256SUMS") }' /run/learnbash/needed.sha256
# The last thumbnail takes what is left, until the disk is full.
head -c 1M /dev/zero > thumbnails/013.png 2> /dev/null || true
chown -R learner:learner /srv/shop /srv/archive
