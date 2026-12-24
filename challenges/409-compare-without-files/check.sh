# shellcheck shell=bash
. /usr/local/lib/learnbash/check-lib.sh
given=$(answer_trimmed)
[ -n "$given" ] || fail "Type the article code into the answer box first."
code=${given^^}
[[ $code != *LM-404*LM-440* && $code != *LM-440*LM-404* ]] || fail "Those are the two articles that differ. Enter only the one that is on the website, but not in the warehouse."
code=${code#[<>]}
code=${code# }
code=${code%% *}
case $code in
  LM-404) ;;
  LM-440) fail "LM-440 is in the warehouse, but not on the website. You are looking for the opposite." ;;
  [A-Z][A-Z]-[0-9][0-9][0-9])
    grep -q "^$code " "$EXPECTED/website.txt" || fail "$code isn't in either list."
    fail "$code is in both lists, only on different lines. The order has to be the same before you compare." ;;
  *) fail "Enter the article's code, for example BT-201." ;;
esac

unchanged website.txt warehouse.txt || fail "LM-404 is the article. But the two lists should stay as they were: one of them has changed. Press Reset to get it back."
extra=()
for file in "$LEARNER_HOME"/*; do
  case ${file##*/} in
    website.txt | warehouse.txt) ;;
    *) extra+=("~/${file##*/}") ;;
  esac
done
[ ${#extra[@]} = 0 ] || fail "LM-404 is the article. But something is left over in the home folder: ${extra[*]}. Remove it, or find the article without extra files."
pass "LM-404, the brass reading lamp. Found, and not a single file left behind."
