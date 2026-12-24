# shellcheck shell=bash
. /usr/local/lib/learnbash/check-lib.sh
file=$LEARNER_HOME/webshop.tar.gz
diff -r "$LEARNER_HOME/webshop" "$EXPECTED/original" > /dev/null || fail "Something in ~/webshop has changed. Press Reset to get it back: leave things out of the archive, not out of the project."
[ -e "$file" ] || fail "There is no ~/webshop.tar.gz yet."
[ -s "$file" ] || fail "~/webshop.tar.gz is empty. Was there an error message in the terminal?"
if ! gzip -t "$file" 2> /dev/null; then
  tar -tf "$file" > /dev/null 2>&1 && fail "~/webshop.tar.gz is an archive, but it isn't compressed with gzip, as .gz promises."
  fail "~/webshop.tar.gz isn't a complete compressed archive. Was there an error message in the terminal?"
fi

unpacked=$(mktemp -d /run/learnbash/unpacked.XXXXXX)
tar -xzf "$file" -C "$unpacked" 2> /dev/null || fail "~/webshop.tar.gz can't be unpacked. Was there an error message in the terminal?"
cd "$unpacked" || exit 1
shopt -s nullglob dotglob
top=(*)
if [ "${#top[@]}" != 1 ] || [ "${top[0]}" != webshop ]; then
  [ ! -d home/learner/webshop ] || fail "Whoever unpacks this gets the folders home/learner/webshop. The paths in the archive should begin with webshop/."
  fail "Unpacking should give one folder, webshop. It gives ${#top[@]}, for example: ${top[0]-nothing}"
fi
left=$(find webshop -name cache | head -n 1)
[ -z "$left" ] || fail "The archive still contains the folder $left"
left=$(find webshop -name '*.tmp' | head -n 1)
[ -z "$left" ] || fail "The archive still contains the file $left"
missing=$(cd "$EXPECTED" && find webshop | sort | while IFS= read -r path; do [ -e "$unpacked/$path" ] || { echo "$path"; break; }; done)
[ -z "$missing" ] || fail "This belongs in the archive but isn't there: $missing"
diff -r webshop "$EXPECTED/webshop" > /dev/null || fail "The archive has something in it that isn't in the project: $(diff -rq webshop "$EXPECTED/webshop" | head -n 1)"
pass "Small and complete: the project without its cache and without half-finished files."
