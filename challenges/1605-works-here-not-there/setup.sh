# shellcheck shell=bash
. /usr/local/lib/learnbash/setup-lib.sh
cd "$LEARNER_HOME" || exit 1
mkdir -p shelf .cache /usr/local/bin "$EXPECTED"   # crontab keeps a copy of the old list in ~/.cache
# A program that somebody installed by hand: a terminal finds it, cron doesn't.
cat > /usr/local/bin/to-euro <<'EOF'
#!/bin/bash
# Usage: to-euro FILE
# Prints the lines of FILE (product,price in pounds) with the price in euros.
[ -r "${1-}" ] || { echo "to-euro: cannot read ${1:-the file}" >&2; exit 1; }
awk -F, '{ printf "%-20s %7.2f EUR\n", $1, $2 * 1.17 }' "$1"
EOF
chmod 755 /usr/local/bin/to-euro
awk 'BEGIN {
  n = split("enamel mug|oil lamp|bread board|tea towel|wool blanket|glass jar|door mat|wall clock|" \
    "candle holder|wooden spoon|cast iron pan|hot water bottle|egg timer|coat hook|picture frame|step stool", name, "|")
  srand(1605)
  for (i = 1; i <= n; i++) printf "%s,%.2f\n", name[i], 3 + int(rand() * 4200) / 100
}' > shelf/prices.csv
cat > shelf/make-list.sh <<'EOF'
#!/bin/bash
# Makes the list for the shelf labels: every product with its price in euros.
to-euro prices.csv > list.txt
echo "$(wc -l < list.txt) products in the list"
EOF
chmod 755 shelf/make-list.sh
# The list that Marisol made by hand some days ago, before the new prices.
head -n 14 shelf/prices.csv | awk -F, '{ printf "%-20s %7.2f EUR\n", $1, $2 * 1.12 }' > shelf/list.txt
touch -d '4 days ago 08:12' shelf/list.txt
# What cron has left behind: an empty list in the wrong place.
: > list.txt
touch -d 'today 06:00' list.txt
fix_owner
crontab -u learner - <<'EOF'
# minute hour day month weekday  command
0 6 * * * /home/learner/shelf/make-list.sh
EOF
start_cron
