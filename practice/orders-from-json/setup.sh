# shellcheck shell=bash
. /usr/local/lib/learnbash/setup-lib.sh
cd "$LEARNER_HOME" || exit 1
mkdir -p "$EXPECTED"
{
  printf '{\n  "shop": "Harbour Goods",\n  "week": 51,\n  "status": "complete",\n  "orders": [\n'
  separator=""
  while IFS='|' read -r id status total name note; do
    printf '%s    {\n      "id": %s,\n      "customer": {\n        "name": "%s",\n        "city": "Bergen"\n      },\n' "$separator" "$id" "$name"
    printf '      "status": "%s",\n      "note": "%s",\n      "total": %s\n    }' "$status" "$note" "$total"
    separator=$',\n'
    [ "$status" != unpaid ] || printf '%s\t%s\n' "${name//\\/}" "$total" >> "$EXPECTED/unpaid.tsv"
  done
  printf '\n  ]\n}\n'
} > orders.json <<'EOF'
1041|paid|84.5|Ada Lovelace|
1042|unpaid|129|Berg & Sons|call before delivery
1043|unpaid|9.95|Kim Berg|
1044|refunded|47.95|Lena Fischer|was unpaid for two weeks
1045|unpaid|1204.35|Sam O'Brien|
1046|paid|16|Priya Nair|
1047|cancelled|230.5|Tomasz Nowak|never paid
1048|unpaid|84.5|Nikos \"Nick\" Pappas|
1049|paid|129|Berg & Sons|paid, thank you
1050|unpaid|23.4|Kim Berg|second order
1051|paid|1204.35|Oda Ceramics|
EOF
keep orders.json
fix_owner
