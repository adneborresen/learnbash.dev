# shellcheck shell=bash
. /usr/local/lib/learnbash/setup-lib.sh
mkdir -p "$EXPECTED"
cat > "$EXPECTED/notice.txt" <<'EOF'
WINTER SALE
Every order over $20 ships for free.
Gift cards: $25, $50 or $100.

It's on until 6 January.
EOF
fix_owner
