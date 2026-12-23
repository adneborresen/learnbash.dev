# shellcheck shell=bash
. /usr/local/lib/learnbash/setup-lib.sh
cd "$LEARNER_HOME" || exit 1
cat > freight.txt <<'EOF'
France;120;none
Germany;95;none
Japan;640;customs
New Zealand;985;customs
Norway;210;customs
Portugal;256;none
Spain;180;none
EOF
cat > freight.sh <<'EOF'
#!/bin/bash
# ./freight.sh COUNTRY

# What does a pallet to this country cost?
price_to() {
  local price
  price=$(grep "^$1;" ~/freight.txt | cut -d ";" -f 2)
  return "$price"
}

# Does it need customs papers?
needs_customs() {
  if grep "^$1;.*;customs$" ~/freight.txt > /dev/null; then
    echo "yes"
  else
    echo "no"
  fi
}

price_to "$1"
price=$?
echo "A pallet to $1 costs $price EUR."
if needs_customs "$1"; then
  echo "Add the customs papers."
fi
EOF
chmod 755 freight.sh
keep freight.txt
fix_owner
