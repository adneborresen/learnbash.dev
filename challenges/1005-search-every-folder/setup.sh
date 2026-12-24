# shellcheck shell=bash
. /usr/local/lib/learnbash/setup-lib.sh
cd "$LEARNER_HOME" || exit 1
mkdir -p shop/{checkout/rules,config,logs,newsletters,orders/{06,07,08},partners/fairs}
cd shop || exit 1

# Customers have used the code all summer: it is in most orders and all over the log.
awk 'BEGIN {
  for (i = 0; i < 66; i++) {
    month = 6 + int(i / 22); file = sprintf("orders/%02d/%d.txt", month, 5210 + i * 7)
    printf "order: %d\nvoucher: %s\ntotal: %d.%02d\n", 5210 + i * 7, i % 6 == 4 ? "none" : "SUMMER15", 18 + i * 37 % 90, i * 23 % 100 > file
    close(file)
  }
  for (i = 0; i < 260; i++)
    printf "%02d:%02d checkout %s\n", 8 + int(i / 20), i * 3 % 60, i % 4 == 1 ? "payment accepted" : "voucher SUMMER15 accepted" > "logs/checkout.log"
}'
printf 'Summer sale!\nUse the code SUMMER15 until 31 August.\n' > newsletters/july.txt
printf 'Last days of the summer sale.\nYour code: SUMMER15\n' > newsletters/august.txt
printf 'New lamps for dark evenings.\n' > newsletters/october.txt

printf 'name = Harbour Street Home\ncurrency = EUR\n' > config/shop.conf
printf 'server = mail.example\nsender = orders@shop.example\n' > config/mail.conf
printf 'theme = winter\nbanner = none\n' > config/website.conf
printf 'cards = yes\ninvoice = business only\n' > checkout/payment.conf
printf 'free_from = 60\nexpress = 9.90\n' > checkout/rules/shipping.conf
printf '# The summer sale is over.\nWELCOME5 = 5\nGIFT10 = 10\n' > checkout/rules/vouchers.conf
printf '# The summer sale is on!\nWELCOME5 = 5\nSUMMER15 = 15\n' > checkout/rules/vouchers.conf.old
printf 'COURIER5 = 5\n' > partners/couriers.conf
printf '# For visitors of the garden fair in June\nSUMMER15 = 15\nGARDEN5 = 5\n' > partners/fairs/garden-fair.conf
printf 'BOOKS10 = 10\n' > partners/fairs/book-fair.conf
fix_owner
