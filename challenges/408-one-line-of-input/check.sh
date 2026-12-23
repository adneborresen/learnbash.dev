# shellcheck shell=bash
. /usr/local/lib/learnbash/check-lib.sh
given=$(answer_trimmed)
[ -n "$given" ] || fail "Type the pick-up code into the answer box first."
# The whole line, "Thandiwe van der Merwe = 562928", is fine too.
[[ $given =~ ^Thandiwe\ van\ der\ Merwe\ *=\ *([0-9]+)$ ]] && given=${BASH_REMATCH[1]}
[[ $given =~ ^[0-9]+$ ]] || fail "Enter just the code, the number that ~/pickup.sh prints after the name."
case $given in
  562928) pass "562928: the parcel can go home with its owner." ;;
  866900) fail "866900 is the code for someone called just \"Thandiwe\". The rest of the name didn't reach the script." ;;
  536963 | 876164 | 769426 | 205346) fail "$given is the code for a file name, not for the customer. Look at the name the script printed next to it." ;;
  208308) fail "208308 belongs to Thandeka van der Merwe. The customer's name is Thandiwe van der Merwe." ;;
  144544) fail "144544 belongs to Thandiwe van Wyk. The customer's name is Thandiwe van der Merwe." ;;
  301963 | 960482 | 614286 | 397590) fail "$given belongs to another customer in ~/today.txt. Thandiwe van der Merwe isn't in that file." ;;
esac
fail "$given isn't the code for Thandiwe van der Merwe. Did the script print exactly that name next to it?"
