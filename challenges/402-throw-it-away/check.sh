# shellcheck shell=bash
. /usr/local/lib/learnbash/check-lib.sh
need_script leftovers.sh executable

# One more upload breaks off before the check, so a script that only prints the three names fails.
photos=/srv/photos
new=$photos/returns/rt-701.jpg.part
trap 'rm -rf "$photos/returns"' EXIT
mkdir -p "$photos/returns"
touch "$new"
chmod 755 "$photos/returns"

true > /run/learnbash/before
run_script leftovers.sh

printed=()
errors=()
[ -z "$out" ] || mapfile -t printed <<< "$out"
[ -z "$err" ] || mapfile -t errors <<< "$err"
# lists FILE: the script printed this name (./shop/... after "cd /srv/photos" is fine too)
lists() { [[ $'\n'$out$'\n' == *$'\n'"$1"$'\n'* || $'\n'$out$'\n' == *$'\n'"./${1#"$photos/"}"$'\n'* ]]; }
found=0
while IFS= read -r line; do
  lists "$line" && found=$((found + 1))
done < "$EXPECTED/found"

if [ "$found" = 0 ]; then
  [[ $err != *"\`2'"* ]] || fail "find received the 2 as an ordinary word and stopped: $err. The 2 and the arrow belong together, without a space."
  case ${#errors[@]} in
    0) fail "The errors are gone, but so are the results: the script prints none of the 3 unfinished uploads." ;;
    1) fail "The script finds nothing any more and prints this instead: $err" ;;
    *) fail "The script still prints ${#errors[@]} error messages, and the files it finds are gone. It should be the other way round." ;;
  esac
fi
[ -z "$err" ] || fail "When ~/leftovers.sh runs, it still prints error messages: ${#errors[@]} lines. The change has to be inside the script."
[[ $out != *"Permission denied"* ]] || fail "The error messages are still printed, mixed with the files that were found."
((found == 3)) || fail "The script should print all 3 unfinished uploads. It printed $found of them."
lists "$new" || fail "The script prints the 3 unfinished uploads of today. But when another one appears in /srv/photos/returns, the script doesn't print it. It should still search all of /srv/photos."
other=$(grep -m 1 -v '\.part$' <<< "$out") && fail "The script should print only the unfinished uploads. It also prints: $other"
((${#printed[@]} == 4)) || fail "The script should print every unfinished upload once. It printed ${#printed[@]} lines for 4 files."

kept=$(find "$sandbox" /tmp -type f -newer /run/learnbash/before -exec grep -l "Permission denied" {} + 2>/dev/null)
[ -z "$kept" ] || fail "The script prints only the results now, but it saves the error messages in a file: ${kept##*/}. Nobody needs them, so throw them away instead."
pass "Three lines in the mail, all of them useful."
