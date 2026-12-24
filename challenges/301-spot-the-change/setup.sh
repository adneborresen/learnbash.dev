# shellcheck shell=bash
. /usr/local/lib/learnbash/setup-lib.sh
cd "$LEARNER_HOME" || exit 1
mkdir -p prices
cat > prices/march.txt <<'EOF'
BD-101;Pillow case, white;9.50
BD-102;Pillow case, blue;9.50
BD-110;Duvet cover, white;39.00
BD-111;Duvet cover, blue;39.00
BD-120;Wool blanket;64.90
BT-201;Hand towel;7.90
BT-202;Bath towel;14.90
BT-203;Bath mat;16.50
BT-210;Soap dish, oak;11.20
BT-211;Toothbrush cup, oak;11.20
KT-301;Chopping board, small;12.40
KT-302;Chopping board, large;21.90
KT-310;Bread knife;24.00
KT-311;Paring knife;13.80
KT-320;Mixing bowl, 2 litres;15.60
KT-321;Mixing bowl, 4 litres;22.30
KT-330;Tea towel, striped;6.50
KT-331;Oven glove;8.75
KT-340;Coffee grinder;45.30
KT-341;Coffee filter holder;17.90
KT-342;Tea pot, 1 litre;32.00
LM-401;Table lamp, brass;52.00
LM-402;Table lamp, black;52.00
LM-410;Desk lamp, white;34.50
LM-411;Desk lamp, black;34.80
LM-420;Floor lamp, brass;89.00
LM-421;Floor lamp, black;89.00
LM-430;Lamp shade, linen;27.40
OF-501;Paper tray;10.90
OF-502;Pen holder;8.20
OF-503;Letter opener;12.90
OF-510;Notebook, lined;5.40
OF-511;Notebook, plain;5.40
OF-520;Wall calendar;14.20
OF-530;Bookends, pair;19.80
ST-601;Storage box, small;9.90
ST-602;Storage box, medium;13.90
ST-603;Storage box, large;18.50
ST-610;Laundry basket;29.90
ST-620;Coat hook, single;4.80
ST-621;Coat rack, five hooks;35.40
ST-630;Shoe rack;42.70
EOF
# One price with two digits swapped, and one new product.
awk '{ sub(/^(LM-410;.*;)34\.50$/, "LM-410;Desk lamp, white;43.50"); print }
     /^OF-520/ { print "OF-521;Desk planner;18.90" }' prices/march.txt > prices/april.txt
fix_owner
