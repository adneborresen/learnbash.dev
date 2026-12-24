# shellcheck shell=bash
. /usr/local/lib/learnbash/setup-lib.sh
cd "$LEARNER_HOME" || exit 1
printf 'mug;14\ntea set;27\ntray;9\nteapot;3\nkettle;14\nteapot lid;31\nbowl;22\n' > shelves.txt
cat > picking-list.sh <<'EOF'
#!/bin/bash
# ./picking-list.sh PRODUCT ...

# Prints the shelf of a product.
show_shelf() {
  number=$(grep "^$1;" ~/shelves.txt | cut -d ";" -f 2)
  echo "$1: shelf $number"
}

number=1
for product in "$@"; do
  echo "Step $number"
  show_shelf
  number=$((number + 1))
done
EOF
chmod 755 picking-list.sh
keep shelves.txt
fix_owner
