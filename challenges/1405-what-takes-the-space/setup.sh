# shellcheck shell=bash
. /usr/local/lib/learnbash/setup-lib.sh
mkdir -p /srv/team
mount -t tmpfs -o size=5M,mode=755 /dev/vdb1 /srv/team
cd /srv/team || exit 1
mkdir -p amina bjorn carla farida/orders haruto ivana joseph kwame luis/website/{old,new} \
  mei/videos/{raw,cut} mei/for-the-fair oskar/fonts priya thandiwe zanele/pictures

# Spaces instead of films and pictures: only the size matters. One awk writes them all.
awk '
  { printf "%" $1 "s", "" > $2; close($2) }
  END {
    # Farida has the most files, all of them small.
    for (i = 1; i <= 45; i++) { file = "farida/orders/" 7300 + i ".txt"; print "order " 7300 + i > file; close(file) }
  }' <<'EOF'
61000 amina/translations.txt
7000 bjorn/notes.txt
95000 carla/price-list.pdf
33000 haruto/packing.pdf
14000 ivana/rota.csv
90000 joseph/courier-contract.pdf
2500 kwame/todo.txt
410000 luis/website/old/shop.sql
420000 luis/website/new/shop.sql
260000 luis/website/new/banner.png
430000 mei/videos/raw/candles-1.mp4
390000 mei/videos/raw/candles-2.mp4
310000 mei/videos/cut/candles.mp4
160000 mei/for-the-fair/poster.png
900000 oskar/fonts/all-fonts.zip
61000 oskar/letter.pdf
83000 priya/invoices.pdf
46000 thandiwe/budget.csv
210000 zanele/pictures/team.jpg
190000 zanele/pictures/office.jpg
EOF
