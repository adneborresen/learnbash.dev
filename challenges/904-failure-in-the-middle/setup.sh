# shellcheck shell=bash
. /usr/local/lib/learnbash/setup-lib.sh
cd "$LEARNER_HOME" || exit 1
cat > read-till <<'EOF'
#!/bin/bash
# Reads today's sales from a till in the shop: ./read-till NUMBER
case $1 in
  1)
    printf '%s\n' "24.00 teapot" "8.50 mug" "129.00 desk lamp" "14.00 tray" "39.00 kettle" "6.20 bowl"
    ;;
  2)
    printf '%s\n' "9.80 candle" "64.00 blanket" "112.00 mirror"
    echo "read-till: connection to till 2 lost after 3 of 48 sales" >&2
    exit 5
    ;;
  *)
    echo "read-till: there is no till ${1:-without a number}" >&2
    exit 1
    ;;
esac
EOF
cat > sales.sh <<'EOF'
#!/bin/bash
# Saves the sales of one till, highest first: ./sales.sh 1
if ~/read-till "$1" | sort -nr > ~/sales-"$1".txt; then
  echo "Till $1: complete."
else
  echo "Till $1: something is missing." >&2
  exit 1
fi
EOF
chmod 755 read-till sales.sh
keep read-till
fix_owner
