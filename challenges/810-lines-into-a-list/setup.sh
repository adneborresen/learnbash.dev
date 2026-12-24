# shellcheck shell=bash
. /usr/local/lib/learnbash/setup-lib.sh
cd "$LEARNER_HOME" || exit 1
printf 'Mary Ann Okafor\nPriya Nair *\nLars Holm\nCarmen del Rio *\nYusuf Demir' > guests.txt
cat > card-sheet.sh <<'EOF'
#!/bin/bash
# Prints place cards, up to eight on each sheet: card-sheet.sh NAME...
n=0
for name in "$@"; do
  if (( n % 8 == 0 )); then
    echo "--- sheet $((n / 8 + 1)) ---"
  fi
  echo "[ $name ]"
  n=$((n + 1))
done
EOF
cat > cards.sh <<'EOF'
#!/bin/bash
# Prints a place card for every guest.
guests=($(cat ~/guests.txt))
~/card-sheet.sh "${guests[@]}"
echo "Guests: ${#guests[@]}"
EOF
chmod 755 card-sheet.sh cards.sh
keep guests.txt card-sheet.sh
fix_owner
