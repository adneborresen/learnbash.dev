# shellcheck shell=bash
. /usr/local/lib/learnbash/setup-lib.sh
cd "$LEARNER_HOME" || exit 1
mkdir desk templates
cat > desk/reply.txt <<'EOF'
Hello,

we are sorry that something went wrong with your order.
Please tell us your order number, and we will look into it today.

Your shop
EOF
printf 'Ask Ivan about the opening hours.\nCall the courier.\n' > desk/notes.txt
# One template is Deeqa's file itself. Another file has two names as well, but it isn't hers.
for name in complaint refund return; do cat desk/reply.txt > templates/$name.txt; done
ln desk/reply.txt templates/delay.txt
ln templates/return.txt templates/exchange.txt
printf 'Hello,\n\nthank you for your order. It leaves our warehouse today.\n' > templates/shipped.txt
printf 'Hello,\n\nhappy birthday from all of us.\n' > templates/birthday.txt
touch -d '2026-12-14 09:05' desk/* templates/*
fix_owner
