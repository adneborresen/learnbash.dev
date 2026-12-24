# shellcheck shell=bash
. /usr/local/lib/learnbash/setup-lib.sh
cd "$LEARNER_HOME" || exit 1
cat > packing.txt <<'EOF'
Fragile parcels

  1. Paper on all four sides
  2. Shake the box: do you hear anything?
  3. Sticker on the top, from
       \\office\labels\new
EOF
printf 'Questions? Ask Nela' >> packing.txt
printf 'The break room is closed on Friday.\n  Coffee is in the office.\n' > "break room.txt"
cat > show-line.sh <<'EOF'
#!/bin/bash
# Adds one line of text to the display above the packing tables.
echo "[$1]" >> ~/display.txt
EOF
cat > show.sh <<'EOF'
#!/bin/bash
for line in $(cat "$1"); do
  ~/show-line.sh "$line"
done
EOF
chmod 755 show-line.sh show.sh
keep show-line.sh
fix_owner
