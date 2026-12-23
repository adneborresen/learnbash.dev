# shellcheck shell=bash
. /usr/local/lib/learnbash/check-lib.sh
[ -f /etc/hosts ] || fail "There is no /etc/hosts any more, so this machine has forgotten all names. Press Reset to get it back."

# For each name its address before and now, as the system reads them: the first line with the name counts.
declare -A before now
while read -r name was is; do before[$name]=$was now[$name]=$is; done < <(awk '
  { file = FILENAME == "/etc/hosts" ? "now" : "before"; sub(/#.*/, ""); $0 = tolower($0) }
  { for (i = 2; i <= NF; i++) if (!((file, $i) in address)) address[file, $i] = $1 }
  END {
    n = split("stock.test localhost learnbash till.test till labels.test old-stock.test", name, " ")
    for (i = 1; i <= n; i++)
      print name[i], (("before", name[i]) in address ? address["before", name[i]] : "-"), (("now", name[i]) in address ? address["now", name[i]] : "-")
  }' "$EXPECTED/hosts" /etc/hosts)

if [ "${now[stock.test]}" = - ]; then
  grep -qE '^[[:space:]]*[^#]*stock\.test[[:space:]]+[0-9.]+' /etc/hosts &&
    fail "The name is in /etc/hosts, but the line should begin with the address, and the name comes after it."
  [ "${now[till.test]}" != - ] || fail "The names that were in /etc/hosts before are gone. Press Reset to get them back."
  fail "This machine doesn't know the name stock.test yet: getent hosts stock.test finds nothing."
fi
for name in localhost learnbash till.test till labels.test old-stock.test; do
  [ "${now[$name]}" != - ] || fail "This machine knows stock.test now. But it has forgotten the name $name, which was in /etc/hosts before."
  [ "${now[$name]}" = "${before[$name]}" ] || fail "This machine knows stock.test now. But $name leads to ${now[$name]}, and before it was ${before[$name]}."
done
[ "${now[stock.test]}" = 127.0.0.44 ] || fail "This machine takes ${now[stock.test]} for the address of stock.test. In ~/new-system.txt it is another one."
page=$(as_learner curl -s -m 5 http://stock.test/)
[[ $page == *"new system"* ]] || fail "The name is right, but http://stock.test/ doesn't answer with the page of the new system."
pass "This machine knows stock.test, before everybody else does. Chinedu can begin."
