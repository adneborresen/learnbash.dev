# shellcheck shell=bash
. /usr/local/lib/learnbash/setup-lib.sh
allow_sudo
cat >> /etc/passwd <<'EOF'
checkout:x:998:998:Checkout of the online shop:/var/empty:/sbin/nologin
arjun:x:1001:1001:Arjun Nair:/home/arjun:/bin/bash
EOF
cat >> /etc/group <<'EOF'
checkout:x:998:
arjun:x:1001:
logistics:x:1101:arjun,checkout
EOF
mkdir -p /etc/checkout/{delivery,mail,payment,shop}
cd /etc/checkout || exit 1
printf 'up to 2 kg: 4.90\nup to 10 kg: 7.90\n' > delivery/prices.txt
printf 'zone 1: DE AT\nzone 2: FR IT NL\n' > delivery/zones.txt
printf 'bank=example\nkey=only-for-this-exercise\n' > payment/bank.txt
printf 'visa\nmastercard\n' > payment/cards.txt
printf 'vouchers are valid for three years\n' > payment/vouchers.txt
printf 'open=yes\n' > shop/state.txt
printf 'mugs\nlamps\nblankets\n' > shop/categories.txt
printf 'EUR\n' > shop/currency.txt
printf 'Thank you for your order. You have paid AMOUNT.\n' > mail/receipt.txt
# Closed for you, but not for checkout: through its group, and as its owner.
chgrp logistics delivery/*
chmod 640 delivery/*
chown checkout:checkout payment/bank.txt
chmod 600 payment/bank.txt
chgrp checkout payment/cards.txt
chown -R learner:learner mail
chmod 700 mail
