# shellcheck shell=bash
. /usr/local/lib/learnbash/setup-lib.sh
cd "$LEARNER_HOME" || exit 1
# 23 dates (month-day-year) on 13 of 19 lines. TX-40-2200 fits (..)-(..)-(....), and the
# phone numbers and LT-07-15-22 fit three groups of [0-9]+.
cat > orders.txt <<'EOF'
Lakeshore Lighting Co., orders of Harbour Street Goods, list of 12-08-2026
Questions: Mr Kowalski, 312-555-0142, or the office, 312-555-0100

Order 11-2044, placed 11-30-2026, arrives 01-14-2027: 40 desk lamps
Order 11-2051, placed 11-30-2026, arrives 02-03-2027: 12 floor lamps, model TX-40-2200
Order 11-2060, placed 12-01-2026, arrives 01-22-2027: 200 bulbs, 40-60 watt
Order 12-2007, placed 12-02-2026, arrives 04-12-2027: 25 garden lamps
Order 12-2009, placed 12-02-2026, cancelled 12-04-2026
Order 12-2013, placed 12-05-2026, arrives 03-05-2027: 60 night lights, model LT-07-15-22
Order 12-2016, placed 12-07-2026, in two parts, 01-29-2027 and 02-26-2027: 80 lamp shades
Order 12-2020, placed 12-08-2026, date of arrival not known yet: 6 wall lamps, model TX-22-1180

The warehouse is closed from 12-24-2026 to 01-03-2027.
The price list of 07-01-2026 is valid until 06-30-2027.
Model TX-40-2200 is replaced by TX-41-2300 on 05-01-2027.
Bulbs come in boxes of 10-20-50.
Trucks: Great Plains Freight, 708-555-0177, pickup from 6-10 a.m.
Payment within 30 days. Next list: 01-05-2027
Part numbers for repairs: 11-19-204, 02-28-77
EOF
keep orders.txt
sed -E 's/([0-9]{2})-([0-9]{2})-([0-9]{4})/\3-\1-\2/g' orders.txt > "$EXPECTED/orders-iso.txt"
sed -E 's/([0-9]{2})-([0-9]{2})-([0-9]{4})/\3-\2-\1/g' orders.txt > "$EXPECTED/swapped.txt"
fix_owner
