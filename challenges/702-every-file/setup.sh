# shellcheck shell=bash
. /usr/local/lib/learnbash/setup-lib.sh
cd "$LEARNER_HOME" || exit 1
mkdir new-products
printf 'Blue mug\nHolds 0.3 litres. Safe in the dishwasher.\n' > "new-products/blue mug.txt"
printf 'Kettle\nBoils a litre of water in three minutes.\n' > new-products/kettle.txt
printf 'Tea set for six\nSix cups, six saucers and a pot.\n' > "new-products/tea set, 6 cups.txt"
printf 'Tray\nOiled oak, 40 x 30 cm.\n' > new-products/tray.txt
printf 'photo of a blue mug\n' > "new-products/blue mug.jpg"
printf 'Texts: please check the spelling before Thursday.\n' > new-products/to-do.md
cat > add-returns.sh <<'EOF'
#!/bin/bash
echo "Free returns within 30 days." >> ~/new-products/*.txt
EOF
chmod 755 add-returns.sh
fix_owner
