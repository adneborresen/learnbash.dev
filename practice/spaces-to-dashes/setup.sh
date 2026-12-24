# shellcheck shell=bash
. /usr/local/lib/learnbash/setup-lib.sh
cd "$LEARNER_HOME" || exit 1
mkdir -p "manuals/old versions" "$EXPECTED/manuals"
# The name now and the name it should get.
while IFS='|' read -r now new; do
  for file in "manuals/$now" "$EXPECTED/manuals/$new"; do printf 'Manual: %s\n' "$now" > "$file"; done
done <<'EOF'
coffee machine manual.pdf|coffee-machine-manual.pdf
kettle  2 litres.pdf|kettle--2-litres.pdf
scale v1.2 final.pdf|scale-v1.2-final.pdf
- read me first.txt|--read-me-first.txt
What's new (draft).txt|What's-new-(draft).txt
price list.csv|price-list.csv
toaster.pdf|toaster.pdf
hand-mixer.pdf|hand-mixer.pdf
EOF
printf 'Manual: coffee machine, first edition\n' > "manuals/old versions/coffee machine manual.pdf"
printf 'Manual: grill, sold out\n' > "manuals/old versions/table grill.pdf"
cp -a "manuals/old versions" "$EXPECTED/manuals/"
fix_owner
