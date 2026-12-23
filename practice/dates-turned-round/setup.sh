# shellcheck shell=bash
. /usr/local/lib/learnbash/setup-lib.sh
cd "$LEARNER_HOME" || exit 1
cat > events.txt <<'EOF'
12/11/2026 New winter catalogue, photos in /photos/2026/11/02
Sale: from 27/11/2026 to 30/11/2026 (up to 1/2 of the price)
27/11/2026: support is there 24/7
Christmas market in the old town, 05/12/2026-20/12/2026, stand 14/15

Last orders for Christmas: 18/12/2026
Party of the team on 19/12/2026, 18:30. Tell Mei (extension 21/404) if you come.
Closed: 24/12/2026, 25/12/2026, 26/12/2026 and 01/01/2027
Already in the new calendar: 2027-01-08 stocktaking
Rent for the stand is due on 11/01/2027
12/02/2027
EOF
mkdir -p "$EXPECTED"
cat > "$EXPECTED/events.txt" <<'EOF'
2026-11-12 New winter catalogue, photos in /photos/2026/11/02
Sale: from 2026-11-27 to 2026-11-30 (up to 1/2 of the price)
2026-11-27: support is there 24/7
Christmas market in the old town, 2026-12-05-2026-12-20, stand 14/15

Last orders for Christmas: 2026-12-18
Party of the team on 2026-12-19, 18:30. Tell Mei (extension 21/404) if you come.
Closed: 2026-12-24, 2026-12-25, 2026-12-26 and 2027-01-01
Already in the new calendar: 2027-01-08 stocktaking
Rent for the stand is due on 2027-01-11
2027-02-12
EOF
cp events.txt "$EXPECTED/original.txt"
fix_owner
