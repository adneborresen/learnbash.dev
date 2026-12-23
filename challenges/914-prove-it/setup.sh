# shellcheck shell=bash
. /usr/local/lib/learnbash/setup-lib.sh
cd "$LEARNER_HOME" || exit 1
cat > discount.sh <<'EOF'
# Used by the web shop and the till.
# discount QUANTITY: prints the discount in percent.
discount() {
  if (( $1 > 50 )); then
    echo 10
  elif (( $1 >= 10 )); then
    echo 5
  else
    echo 0
  fi
}
EOF
fix_owner
