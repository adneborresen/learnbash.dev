# shellcheck shell=bash
. /usr/local/lib/learnbash/setup-lib.sh
cd "$LEARNER_HOME" || exit 1
# 23 products. Three lines are repeated exactly; KT-1107 is there twice with the
# old and the new category, so those lines are only equal after the correction.
# "Kitchenware rack" is a product name. No two products have the same stock.
cat > export.txt <<'EOF'
code;name;category;brand;stock
KT-1101;Chopping board;Kitchenware;Nordlys;87
KT-1102;Salad bowl;Kitchenware;Oak & Iron;12
BT-2204;Bath towel;Bathroom;Marisol;140
# page 2
KT-1107;Pepper mill;Kitchen;NORDLYS;9
BT-2209;Soap dish #2;Bathroom;Tanaka;31
GD-3310;Watering can;Garden;Oak & Iron;24
KT-1101;Chopping board;Kitchenware;Nordlys;87
ST-4405;Kitchenware rack;Storage;tanaka;18
LV-5501;Floor cushion;Living room;Marisol;56
# KT-1115;Egg timer;Kitchenware;Nordlys;0 (deleted in May)
KT-1112;Bread bin;Kitchenware;nordlys;43
GD-3302;Plant pot;Garden;Verde;205
LV-5507;Wool throw;Living room;Thistle;38
#
KT-1107;Pepper mill;Kitchenware;NORDLYS;9
BT-2215;Laundry bag;Bathroom;marisol;66
ST-4411;Shoe box;Storage;Tanaka;100
GD-3302;Plant pot;Garden;Verde;205
LV-5512;Candle holder;Living room;Oak & Iron;73
KT-1120;Tea strainer;Kitchenware;TANAKA;160
# page 3
GD-3318;Garden twine;Garden;verde;112
ST-4420;Coat hook #5;Storage;Oak & Iron;95
KT-1123;Rolling pin;Kitchenware;Thistle;7
LV-5520;Picture frame;Living room;NORDLYS;61
BT-2221;Bath mat;Bathroom;Thistle;29
LV-5512;Candle holder;Living room;Oak & Iron;73
GD-3325;Seed box;Garden;Verde;50
ST-4426;Laundry basket;Storage;MARISOL;15
KT-1131;Oven glove;Kitchenware;Marisol;78
# end of export
EOF
keep export.txt
tail -n +2 export.txt | grep -v '^#' | sed 's/;Kitchenware;/;Kitchen;/' | sort -u |
  sort -t ';' -k 5 -nr > "$EXPECTED/products.txt"
cut -d ';' -f 4 "$EXPECTED/products.txt" | tr '[:lower:]' '[:upper:]' | sort -u > "$EXPECTED/brands.txt"
fix_owner
