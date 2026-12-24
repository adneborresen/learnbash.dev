# shellcheck shell=bash
. /usr/local/lib/learnbash/setup-lib.sh
cd "$LEARNER_HOME" || exit 1
cat > closing-round.sh <<'EOF'
#!/bin/bash
# Prints the checklist for the closing round.
rooms="Kitchen Cold store Loading bay Office"

echo "Rooms to check:"
for room in $rooms; do
  echo "[ ] $room"
done
EOF
chmod 755 closing-round.sh
fix_owner
