# shellcheck shell=bash
. /usr/local/lib/learnbash/setup-lib.sh
cd "$LEARNER_HOME" || exit 1
# Remarks start with #. Some products have a # in their name, and one remark
# looks like a record.
cat > stock-count.txt <<'EOF'
# Stock count, hall B
# scanner 2, battery 91%
#
HW-1003;Wood screws, box of 200;46
HW-1004;Wood screws, box of 500;18
HW-1010;Wall plugs, grey;75
HW-1022;Picture hooks;132
# aisle 2
HW-1040;Cable reel #3;14
HW-1041;Cable reel #5;9
HW-1055;Tape measure, 5 metres;27
# HW-1055;Tape measure, 5 metres;72 (typing error, see above)
HW-1060;Spirit level;11
PT-2001;Wall paint, chalk white;38
PT-2002;Wall paint, slate;21
#---- lunch break ----
# scanner 2, battery 64%
PT-2010;Touch-up pen #12, oak;60
PT-2011;Touch-up pen #14, walnut;55
PT-2030;Paint roller;42
PT-2031;Roller tray;40
# aisle 4
PT-2045;Masking tape;88
GD-3002;Watering can;16
GD-3007;Plant pot, 14 cm;93
GD-3008;Plant pot, 18 cm;71
#
GD-3015;Garden gloves #8;24
GD-3016;Garden gloves #9;30
GD-3021;Seed tray;52
# end of count
# scanner 2, battery 37%
EOF
keep stock-count.txt
grep -v '^#' stock-count.txt > "$EXPECTED/stock.txt"
fix_owner
