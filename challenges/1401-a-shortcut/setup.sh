# shellcheck shell=bash
. /usr/local/lib/learnbash/setup-lib.sh
cd "$LEARNER_HOME" || exit 1
mkdir office packing-table
cat > packing-table/postage.txt <<'EOF'
POSTAGE, valid from 1 March

letter          1.10
parcel to 2 kg  4.90
parcel to 5 kg  6.70
parcel to 10 kg 9.40
EOF
cat > office/postage.txt <<'EOF'
POSTAGE, valid from 1 December

letter          1.25
parcel to 2 kg  5.60
parcel to 5 kg  7.90
parcel to 10 kg 10.90
EOF
printf 'Tape is in the second drawer.\nHeavy things go to the bottom of the box.\n' > packing-table/notes.txt
printf 'Mon  Joao\nTue  Leila\nWed  Leila\nThu  Joao\nFri  Leila\n' > office/rota.txt
touch -d '2026-03-02 08:40' packing-table/postage.txt
keep office/postage.txt
fix_owner
