# shellcheck shell=bash
. /usr/local/lib/learnbash/setup-lib.sh
cd "$LEARNER_HOME" || exit 1
mkdir plans
printf 'mug 8.50\nteapot 24.00\nkettle 39.00\ntray 14.00\n' > prices.txt
printf 'Winter sale: 27 December to 9 January\nEverything made of wool: 20%% off\n' > "plans/winter sale.txt"
cat > keep <<'EOF'
#!/bin/bash
# Usage: ./keep FILE
EOF
chmod 755 keep
fix_owner
