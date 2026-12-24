# shellcheck shell=bash
. /usr/local/lib/learnbash/setup-lib.sh
cd "$LEARNER_HOME" || exit 1
cat > delivery-note.txt <<'EOF'
DELIVERY NOTE 88-1207
Article:           coffee mug, blue

Pallets:           14
Boxes per pallet:  36
Mugs per box:      24

Damaged boxes:     29   (do not sell)
EOF
fix_owner
