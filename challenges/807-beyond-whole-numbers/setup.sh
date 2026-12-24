# shellcheck shell=bash
. /usr/local/lib/learnbash/setup-lib.sh
cd "$LEARNER_HOME" || exit 1
cat > unit-price.sh <<'EOF'
#!/bin/bash
# Prints what one piece costs: unit-price.sh PACK_PRICE PIECES
echo "$(($1 / $2)) EUR each"
EOF
chmod 755 unit-price.sh
fix_owner
