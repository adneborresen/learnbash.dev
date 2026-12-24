# shellcheck shell=bash
. /usr/local/lib/learnbash/setup-lib.sh
cd "$LEARNER_HOME" || exit 1
cat > stock.txt <<'EOF'
Enamel mug;120;8.50
Tea tray;;14.00
Kettle, copper;2;89.00
Kettle;7;39.90
Wool blanket;35;54.00
Rug, blue and white;4;129.00
Bread knife;18;21.75
Desk lamp;;47.50
EOF
keep stock.txt
fix_owner
