# shellcheck shell=bash
. /usr/local/lib/learnbash/setup-lib.sh
cd "$LEARNER_HOME" || exit 1
mkdir -p "$EXPECTED" archive/{2024,2025} cards/{"camera 1","camera 2"}/DCIM/{100,101}/previews \
  cards/{"Ngozi's phone"/previews,"old laptop/2024/shop window"}
# 27 photos on the cards and 4 in the archive. Each has a number in it, so the checker can tell them
# apart whatever they are called. Every camera also keeps a small preview under the same name.
awk '
  /^archive/ { print "photo " NR > $0; print NR "\t" $0 > "/run/learnbash/expected/photos"; next }
  {
    path = "cards/" $0; print "photo " NR > path; print NR "\t" path > "/run/learnbash/expected/photos"
    if (path ~ /laptop/) next
    sub(/[^\/]*$/, "previews/&", path); print "preview " NR > path; previews++
  }
  END { print previews > "/run/learnbash/expected/previews" }' <<'EOF'
archive/2024/2024-05-04_0001.jpg
archive/2024/2024-05-04_0002.jpg
archive/2025/2025-03-08_0001.jpg
archive/2025/2025-03-08 new sign.jpg
camera 1/DCIM/100/2024-11-29_0001.jpg
camera 1/DCIM/100/2024-11-29_0002.jpg
camera 1/DCIM/100/2025-03-08_0001.jpg
camera 1/DCIM/100/2025-03-08_0002.jpg
camera 1/DCIM/101/2025-06-14_0001.jpg
camera 1/DCIM/101/2025-06-14_0002.jpg
camera 1/DCIM/101/2025-06-14_0003.jpg
camera 1/DCIM/101/2026-01-17_0001.jpg
camera 2/DCIM/100/2024-11-29_0001.jpg
camera 2/DCIM/100/2024-12-13_0001.jpg
camera 2/DCIM/100/2025-06-14_0001.jpg
camera 2/DCIM/101/2025-06-14_0002.jpg
camera 2/DCIM/101/2025-12-31_0001.jpg
camera 2/DCIM/101/2026-01-01_0001.jpg
camera 2/DCIM/101/2026-04-02_0001.jpg
Ngozi's phone/2024-12-13 team dinner.JPG
Ngozi's phone/2025-06-14_0001.jpg
Ngozi's phone/2025-09-05 Ngozi and Emre.JPG
Ngozi's phone/2026-04-02 first delivery, 7 am.JPG
Ngozi's phone/2026-04-02 first delivery, 8 am.JPG
Ngozi's phone/2026-08-20 heat.jpg
old laptop/2024/2024-05-04_0001.jpg
old laptop/2024/2024-02-11 empty shop.jpg
old laptop/2024/2025-01-02 stocktaking.jpg
old laptop/2024/2025-01-02 stocktaking (2).jpg
old laptop/2024/shop window/2024-12-01 window.jpg
old laptop/2024/shop window/2025-12-01 window.jpg
EOF
echo "On the photo of the team dinner, from left: Ngozi, Emre, Annika, Joao." > "cards/Ngozi's phone/2024-12-13 who is who.txt"
echo "Card is nearly full." > "cards/camera 2/DCIM/note.txt"
fix_owner
