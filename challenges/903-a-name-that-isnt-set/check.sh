# shellcheck shell=bash
. /usr/local/lib/learnbash/check-lib.sh
need_script forget.sh executable
# shellcheck disable=SC2016 # runs in the copy of the home folder
customers='rm -rf customers; mkdir -p customers/{anna,berg,"anna berg",sato}; for c in customers/*/; do echo data > "$c/address.txt"; done'

# are_left NAME...: these customers still have their folder.
are_left() {
  local name
  for name in "$@"; do [ -f "$sandbox/customers/$name/address.txt" ] || return 1; done
}

# Without a name.
prepare=$customers run_script forget.sh
are_left anna berg "anna berg" sato || fail "Without a name, ./forget.sh still deletes every customer. The rm runs although the name is empty."
[[ $out != *Forgotten* ]] || fail "Without a name, ./forget.sh deletes nothing any more, but it still prints: ${out%%$'\n'*}"
[ "$status" != 0 ] || fail "Without a name, ./forget.sh deletes nothing, but it ends with status 0, as if all was well."

# With a name.
prepare=$customers run_script forget.sh "anna berg"
complaint=${err%$'\n'*} said=${out//$'\n'/ / }
if are_left anna berg "anna berg" sato; then
  fail "Without a name nothing is deleted any more. But ./forget.sh \"anna berg\" doesn't delete that customer, either.${complaint:+ Bash says: ${complaint#*forget.sh: }}"
fi
are_left sato || fail "./forget.sh \"anna berg\" deletes the folders of all customers. Look closely at the name between the quotes after rm."
are_left anna berg || fail "./forget.sh \"anna berg\" deletes the customers \"anna\" and \"berg\". A name with a space needs double quotes around the variable."
[ ! -e "$sandbox/customers/anna berg" ] || fail "./forget.sh \"anna berg\" leaves something of the folder ~/customers/anna berg behind."
[ "$out" = "Forgotten: anna berg" ] || fail "./forget.sh \"anna berg\" should print: Forgotten: anna berg  It printed: ${said:-nothing}"
[ "$status" = 0 ] || fail "./forget.sh \"anna berg\" worked, but its exit status is $status. It should be 0."
pass "One name, one customer. And no name, no deleting."
