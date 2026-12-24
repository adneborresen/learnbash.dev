# shellcheck shell=bash
. /usr/local/lib/learnbash/check-lib.sh
given=$(answer_trimmed)
[ -n "$given" ] || fail "Type the name of the file into the answer box first."
name=${given%/}
name=${name##*/}
case ${name,,} in
  receipt.txt) pass "receipt.txt is readable for everybody, but its folder is closed for checkout. That's why no receipts are sent." ;;
  receipt) fail "Nearly. Enter the whole name of the file, with its ending." ;;
  *receipt.txt*) fail "Nearly. Enter just the name of the file, with nothing before or after it." ;;
  mail) fail "The folder mail is where it goes wrong. Enter the name of the file in it." ;;
  bank.txt) fail "You can't read bank.txt, but it belongs to checkout, so the program can. Test it as the user checkout." ;;
  prices.txt | zones.txt) fail "You can't read $name, but the program can: checkout is in the group logistics. Test it as the user checkout." ;;
  cards.txt | vouchers.txt | state.txt | categories.txt | currency.txt) fail "checkout can read $name. Let the user checkout try all nine files, and look for the error message." ;;
  delivery | payment | shop) fail "$name is a folder. Enter the name of a file, one that the user checkout can't read." ;;
  none | nothing | no) fail "Root can read them all. But the program doesn't run as root, it runs as checkout." ;;
esac
fail "\"${given:0:40}\" isn't one of the files in the folders of /etc/checkout. Let the user checkout try to read all nine."
