# shellcheck shell=bash
. /usr/local/lib/learnbash/setup-lib.sh
cd "$LEARNER_HOME" || exit 1
printf 'Top and back panel\nDoors (2 * 60 cm)\nLegs\nScrews, hinges and glue' > sideboard.txt
printf 'Head and foot\nSides\nLadder, left or right\nUpper slats\nLower slats\nScrews\n' > bunk-bed.txt
cat > box-labels.sh <<'EOF'
#!/bin/bash
# Prints a label for every box of a delivery: box-labels.sh LIST
boxes=($(cat "$1"))

n=0
for box in "${boxes[@]}"; do
  n=$((n + 1))
  echo "Box $n of ${#boxes[@]}: $box"
done
EOF
chmod 755 box-labels.sh
keep sideboard.txt bunk-bed.txt
fix_owner
