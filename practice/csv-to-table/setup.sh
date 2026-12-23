# shellcheck shell=bash
. /usr/local/lib/learnbash/setup-lib.sh
cd "$LEARNER_HOME" || exit 1
cat > stock.csv <<'EOF'
Product,Colour,Stock,Shelf
Mug,white,140,A1
Mug large,white,85,A1
Tea pot,sea green,9,A2
Cake stand with glass lid,clear,12,C4
Bowl,blue,64,B1
Gift card,,1000,desk
Jug,sand,7,A2
Egg cup,light grey,230,B12
EOF
keep stock.csv
fix_owner
