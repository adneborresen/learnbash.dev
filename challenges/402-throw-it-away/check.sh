# shellcheck shell=bash
. /usr/local/lib/learnbash/check-lib.sh
need_script leftovers.sh executable
true > /run/learnbash/before
run_script leftovers.sh

printed=()
errors=()
[ -z "$out" ] || mapfile -t printed <<< "$out"
[ -z "$err" ] || mapfile -t errors <<< "$err"
found=0
while IFS= read -r line; do
  [[ $'\n'$out$'\n' == *$'\n'"$line"$'\n'* ]] && found=$((found + 1))
done < "$EXPECTED/found"

if [ "$found" = 0 ]; then
  case ${#errors[@]} in
    0) fail "The errors are gone, but so are the results: the script prints none of the 3 unfinished uploads." ;;
    1) fail "The script finds nothing any more and prints this instead: $err" ;;
    *) fail "The script still prints ${#errors[@]} error messages, and the files it finds are gone. It should be the other way round." ;;
  esac
fi
[ -z "$err" ] || fail "When ~/leftovers.sh runs, it still prints error messages: ${#errors[@]} lines. The change has to be inside the script."
[[ $out != *"Permission denied"* ]] || fail "The error messages are still printed, mixed with the files that were found."
((found == 3 && ${#printed[@]} == 3)) ||
  fail "The script should print exactly the 3 unfinished uploads. It printed ${#printed[@]} lines, with $found of the 3 in them."

kept=$(find "$sandbox" /tmp -type f -newer /run/learnbash/before -exec grep -l "Permission denied" {} + 2>/dev/null)
[ -z "$kept" ] || fail "The script prints only the results now, but it saves the error messages in a file: ${kept##*/}. Nobody needs them, so throw them away instead."
pass "Three lines in the mail, all of them useful."
