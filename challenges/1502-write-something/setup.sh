# shellcheck shell=bash
. /usr/local/lib/learnbash/setup-lib.sh
cd "$LEARNER_HOME" || exit 1
rm /usr/bin/nano   # on this machine there is only vi
cat > cold-room.txt <<'EOF'
2027-01-12 Filter changed, next time in April
2027-01-08 Door seal is worn, new one ordered
2026-12-21 Lamp at the back replaced
2026-12-03 Nine degrees for an hour, nobody knows why
2026-11-19 Shelf 4 moved away from the fan
EOF
keep cold-room.txt
{ echo "2027-01-14 Door does not close, Omar has been told"; cat cold-room.txt; } > "$EXPECTED/after.txt"
fix_owner
