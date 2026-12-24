# shellcheck shell=bash
. /usr/local/lib/learnbash/setup-lib.sh
cd "$LEARNER_HOME" || exit 1
mkdir -p shop/warehouse/deliveries/incoming shop/warehouse/deliveries/done
printf 'Delivery 88-1207\nCoffee mugs, 14 pallets\n' > shop/warehouse/deliveries/incoming/88-1207.txt
printf 'Delivery 88-1211\nPaper bags, 3 boxes\n' > shop/warehouse/deliveries/incoming/88-1211.txt
printf 'Delivery 88-1198\nBubble wrap, 6 rolls\n' > shop/warehouse/deliveries/done/88-1198.txt
keep .bashrc
fix_owner
