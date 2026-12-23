# shellcheck shell=bash
. /usr/local/lib/learnbash/setup-lib.sh
cd "$LEARNER_HOME" || exit 1
cat > stock.txt <<'EOF'
1250 Enamel mug
4 Tea tray
35 Blanket, 100% wool
118 Teapot, cast iron
9 Garden lantern
640 Napkins (pack of 20)
0 Copper kettle
EOF
cat > stock-list.sh <<'EOF'
#!/bin/bash
# Prints the stock list for the storeroom door.
echo "Product Stock"
while read -r count name; do
  echo "$name $count"
done < ~/stock.txt
EOF
chmod 755 stock-list.sh
keep stock.txt
fix_owner
