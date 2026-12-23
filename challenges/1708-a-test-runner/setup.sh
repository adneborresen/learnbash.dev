# shellcheck shell=bash
. /usr/local/lib/learnbash/setup-lib.sh
cd "$LEARNER_HOME" || exit 1
mkdir tests
cat > shop.sh <<'EOF'
# Functions of the web shop.

# shipping SUM: what shipping costs. It's free from 100 euros on.
shipping() {
  if (( $1 > 100 )); then
    echo 0
  else
    echo 6
  fi
}

# pieces FILE: how many pieces are in a basket, a file with lines like "3 mug".
pieces() {
  awk '{ sum += $1 } END { print sum }' "$1"
}
EOF
cat > tests/basket.sh <<'EOF'
# Tests for the function pieces
source ~/shop.sh
basket=$(printf '3 mug\n2 tea tray\n')

test_missing_basket_is_an_error() {
  if pieces no-such-basket.txt; then
    exit 1
  fi
  exit 0
}

test_all_pieces_are_counted() {
  local result
  result=$(pieces /dev/stdin <<< "$basket")
  echo "The basket has $result pieces."
  [ "$result" = 5 ]
}

test_empty_basket_has_0_pieces() {
  local result
  result=$(pieces /dev/null)
  echo "The empty basket has \"$result\" pieces."
  [ "$result" = 0 ]
}
EOF
cat > tests/shipping.sh <<'EOF'
# Tests for the function shipping
source ~/shop.sh

test_small_orders_cost_6() {
  [ "$(shipping 20)" = 6 ]
}

test_large_orders_are_free() {
  [ "$(shipping 250)" = 0 ]
}

test_shipping_is_free_from_100() {
  echo "An order of 100 euros costs $(shipping 100)."
  [ "$(shipping 100)" = 0 ]
}
EOF
fix_owner
