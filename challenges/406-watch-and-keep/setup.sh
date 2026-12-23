# shellcheck shell=bash
. /usr/local/lib/learnbash/setup-lib.sh
cd "$LEARNER_HOME" || exit 1
cat > stocktake.sh <<'EOF'
#!/bin/bash
# Asks the shelf scanners one after the other. Each needs a moment to answer.
echo "Stocktake of 16 October"
sleep 1
echo "shelf A: 212 items"
sleep 1
echo "shelf B: 97 items"
sleep 1
echo "shelf C: 140 items"
sleep 1
echo "shelf D: 58 items"
echo "total: 507 items"
EOF
chmod 755 stocktake.sh
cat > stocktake.log <<'EOF'
Stocktake of 14 October
shelf A: 230 items
shelf B: 101 items
shelf C: 133 items
shelf D: 71 items
total: 535 items
Stocktake of 15 October
shelf A: 221 items
shelf B: 88 items
shelf C: 149 items
shelf D: 64 items
total: 522 items
EOF
keep stocktake.sh stocktake.log
grep -oP '^echo "\K[^"]*' stocktake.sh > "$EXPECTED/tonight"
fix_owner
