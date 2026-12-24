# shellcheck shell=bash
. /usr/local/lib/learnbash/setup-lib.sh
cd "$LEARNER_HOME" || exit 1
mkdir -p manuals/{kettles/{"K2 travel",K4},lamps/{spares,"wall lamps"},scales,"warranty cards"} "$EXPECTED"
cd manuals || exit 1
awk '{ print "Manual: " $0 > $0 }' <<'EOF'
READ ME FIRST.txt
contents.txt
kettles/K2 travel/K2 English.pdf
kettles/K2 travel/K2 Français.pdf
kettles/K2 travel/K2 Türkçe.pdf
kettles/K4/K4 English.pdf
kettles/K4/K4 Français.pdf
kettles/K4/K4 wiring.svg
kettles/cleaning.pdf
lamps/L10.pdf
lamps/L12.pdf
lamps/L12 (new version).pdf
lamps/bulbs.txt
lamps/spares/order form.pdf
lamps/spares/screws.pdf
lamps/wall lamps/W1.pdf
lamps/wall lamps/W1 mounting.pdf
lamps/wall lamps/W3.pdf
scales/S1 English.pdf
scales/S1 Polski.pdf
scales/batteries.txt
warranty cards/card 2025.pdf
warranty cards/card 2026.pdf
warranty cards/list of partners.txt
EOF
cd .. || exit 1
# A stick knows no permissions, so everything arrives as a "program".
find manuals -type f -exec chmod 744 {} +
find manuals -printf '%y\t%P\n' | sort > "$EXPECTED/things.txt"
fix_owner
