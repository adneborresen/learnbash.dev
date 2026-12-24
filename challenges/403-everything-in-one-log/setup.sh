# shellcheck shell=bash
. /usr/local/lib/learnbash/setup-lib.sh
cd "$LEARNER_HOME" || exit 1
mkdir -p suppliers/{hanami-paper,casa-verde,atelier-dubois,okafor-textiles,kowalski-tools}
cat > suppliers/hanami-paper/prices.txt <<'EOF'
Wrapping paper;4.20
Washi tape, blue;3.10;NEW
Washi tape, red;3.10;NEW
Letter set;12.50
EOF
cat > suppliers/atelier-dubois/prices.txt <<'EOF'
Tea pot, 1 litre;32.00
Butter dish;24.00;NEW
Salad bowl;28.50
EOF
cat > suppliers/okafor-textiles/prices.txt <<'EOF'
Tablecloth, green;39.00;NEW
EOF
cat > suppliers/kowalski-tools/prices.txt <<'EOF'
Bread knife;24.00
Peeler;8.90;NEW
Paring knife;13.80
Oyster knife;17.60;NEW
EOF
chmod 000 suppliers/okafor-textiles/prices.txt

cat > new-products.sh <<'EOF'
#!/bin/bash
# Lists the new products in every supplier's price list.
echo "Hanami Paper"
cd ~/suppliers/hanami-paper && grep NEW prices.txt
echo "Casa Verde"
cd ~/suppliers/casa-verde && grep NEW prices.txt
echo "Atelier Dubois"
cd ~/suppliers/atelier-dubois && grep NEW prices.txt
echo "Okafor Textiles"
cd ~/suppliers/okafor-textiles && grep NEW prices.txt
echo "Kowalski Tools"
cd ~/suppliers/kowalski-tools && grep NEW prices.txt
echo "5 suppliers checked"
EOF
chmod 755 new-products.sh
keep new-products.sh

cat > "$EXPECTED/log" <<'EOF'
Hanami Paper
Washi tape, blue;3.10;NEW
Washi tape, red;3.10;NEW
Casa Verde
grep: prices.txt: No such file or directory
Atelier Dubois
Butter dish;24.00;NEW
Okafor Textiles
grep: prices.txt: Permission denied
Kowalski Tools
Peeler;8.90;NEW
Oyster knife;17.60;NEW
5 suppliers checked
EOF
fix_owner
