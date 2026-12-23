# shellcheck shell=bash
. /usr/local/lib/learnbash/check-lib.sh
given=$(answer_trimmed)
[ -n "$given" ] || fail "Type the name of the file into the answer box first."
[[ $given != *$'\n'* ]] || fail "Enter only one name. Exactly one settings file has the code in it."
# A whole path is fine, also with the line that grep printed after it.
name=${given%%:*}
name=${name##*/}
case $name in
  garden-fair.conf) pass "garden-fair.conf: added for one weekend in June, and forgotten ever since." ;;
  garden-fair) fail "Enter the whole name, with its ending." ;;
  vouchers.conf.old) fail "vouchers.conf.old has the code in it, but its name doesn't end in .conf, so the shop's program never reads it." ;;
  vouchers.conf) fail "vouchers.conf is where Tariq has already removed the code. Another .conf file still has it." ;;
  checkout.log) fail "The log only records what customers did. You are looking for a file that ends in .conf." ;;
  *.txt) fail "$name isn't a settings file. The name you are looking for ends in .conf." ;;
  *.conf)
    [ -n "$(find "$LEARNER_HOME/shop" -name "$name" 2>/dev/null)" ] || fail "There is no file $name in ~/shop."
    fail "$name is a settings file, but SUMMER15 isn't in it." ;;
esac
fail "Enter the name of a file that ends in .conf."
