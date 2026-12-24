# shellcheck shell=bash
. /usr/local/lib/learnbash/setup-lib.sh
cd "$LEARNER_HOME" || exit 1
mkdir -p stock/{hall-a/{aisle-1,aisle-2,aisle-3/upstairs},"hall-b (cold)"/{"left side","right side"},hall-c,hall-d}
# 17 shelves with 1204 items.
while read -r items file; do echo "$items" > "stock/$file"; done <<'EOF'
12 reception.count
140 hall-a/aisle-1/shelf-1.count
96 hall-a/aisle-1/shelf-2.count
0 hall-a/aisle-1/shelf-3.count
75 hall-a/aisle-2/shelf-1.count
210 hall-a/aisle-2/shelf-2.count
33 hall-a/aisle-3/shelf-1.count
58 hall-a/aisle-3/upstairs/shelf-1.count
41 hall-a/aisle-3/upstairs/shelf-2.count
120 hall-b (cold)/left side/fridge.count
64 hall-b (cold)/left side/shelf-1.count
87 hall-b (cold)/right side/shelf-1.count
18 hall-b (cold)/right side/shelf-2.count
105 hall-c/shelf-1.count
44 hall-c/shelf-2.count
92 hall-c/shelf-3.count
9 hall-c/window.count
999 hall-c/shelf-1.count.old
EOF
echo "Empty until March: the painters are here." > stock/hall-d/note.txt
cat > count-stock.sh <<'EOF'
#!/bin/bash
# Adds up what the scanner counted on the shelves in a folder.
shelves=0
items=0
for file in "$1"/*.count; do
  shelves=$((shelves + 1))
  items=$((items + $(cat "$file")))
done
echo "Shelves: $shelves, items: $items"
EOF
chmod 755 count-stock.sh
fix_owner
