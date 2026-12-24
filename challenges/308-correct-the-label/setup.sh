# shellcheck shell=bash
. /usr/local/lib/learnbash/setup-lib.sh
cd "$LEARNER_HOME" || exit 1
# The colour is always followed by a space. Grayson is a brand.
cat > furniture.txt <<'EOF'
FN-1101;Dining chair, Gray seat, Gray legs;79.00
FN-1102;Dining chair, Oak seat, Gray legs;85.00
FN-1103;Dining chair, Oak seat, Black legs;85.00
FN-1110;Bar stool, Gray seat, Black legs;64.50
FN-1111;Bar stool, Gray seat, Gray legs, Gray footrest;69.50
FN-1204;Grayson armchair, Gray fabric, Oak legs;420.00
FN-1205;Grayson armchair, Green fabric, Oak legs;420.00
FN-1206;Cushion for Grayson armchair, Gray fabric;38.00
FN-1210;Grayson sofa, Blue fabric, Gray legs;980.00
FN-1302;Coffee table, Walnut top, Black legs;149.00
FN-1303;Coffee table, Gray marble top, Brass legs;239.00
FN-1308;Side table, Gray top, Gray legs;72.00
FN-1401;Bookcase, White shelves, Gray frame;189.00
FN-1402;Bookcase, White shelves, White frame;179.00
FN-1410;Wall shelf, Oak;44.00
FN-1501;Bed frame, Gray linen headboard, Oak legs;510.00
FN-1507;Bedside table, Gray drawer, White frame;95.00
FN-1508;Bedside table, Green drawer, White frame;95.00
FN-1610;Office chair, Gray mesh back, Gray fabric seat;210.00
FN-1611;Office chair, Black mesh back, Black fabric seat;210.00
EOF
keep furniture.txt
sed 's/Gray /Grey /g' furniture.txt > "$EXPECTED/furniture-uk.txt"
fix_owner
