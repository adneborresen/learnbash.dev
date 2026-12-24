# shellcheck shell=bash
. /usr/local/lib/learnbash/check-lib.sh
unchanged shelves.txt || fail "~/shelves.txt has changed. Press Reset to get it back; only ~/picking-list.sh needs a change."
need_script picking-list.sh executable

# After the list itself, the function is tried out on its own: all variables
# before and after a call. (The ones that change by themselves are left out, and
# an "exit" in the script doesn't count.)
# shellcheck disable=SC2016 # runs in the copy of the home folder
prepare='(
    all() { (set -o posix; set) | grep -vE "^(_|BASH[A-Z_]*|FUNCNAME|PIPESTATUS|LINENO|S?RANDOM|SECONDS|EPOCH[A-Z]*)="; }
    exit() { :; }; . ./picking-list.sh tray > /dev/null 2>&1; unset -f exit
    number=40 product=caller i=caller
    all > .before; show_shelf bowl > .function 2>&1; all > .after
  )' seconds=15 run_script picking-list.sh mug teapot "tea set" kettle

[ "$out" != $'mug: shelf 14\nteapot: shelf 3\ntea set: shelf 27\nkettle: shelf 14' ] || fail "The shelves are right, but the lines \"Step 1\", \"Step 2\" and so on are gone."
want=$'Step 1\nmug: shelf 14\nStep 2\nteapot: shelf 3\nStep 3\ntea set: shelf 27\nStep 4\nkettle: shelf 14'
if [ "$out" != "$want" ]; then
  tried='./picking-list.sh mug teapot "tea set" kettle'
  mapfile -t lines <<<"$out"
  mapfile -t right <<<"$want"
  [ -n "$out" ] || fail "$tried prints nothing.${err:+  The first error message: ${err%%$'\n'*}}"
  [[ ${lines[1]-} != ": shelf"* ]] || fail "$tried still prints \": shelf\" without a product. The function doesn't know which one is meant."
  [ "${lines[1]-}" != "${right[1]}" ] || [ "${lines[2]-}" != "Step 15" ] || fail "The shelf of the mug is right now, but the next step is \"Step 15\". The number of the shelf, 14, got into the count of the steps."
  for i in "${!right[@]}"; do
    [ "${lines[i]-}" = "${right[i]}" ] || fail "$tried: line $((i + 1)) should be \"${right[i]}\". It is \"${lines[i]-}\"."
  done
  fail "$tried prints more than it should. After step 4 there is: ${lines[8]-}"
fi

# The function on its own: it uses its argument and keeps everything else to itself.
function=$(<"$sandbox/.function")
function=${function#bash: line *: }
[ "$function" = "bowl: shelf 22" ] || fail "The list is right. But show_shelf bowl, used on its own, should print: bowl: shelf 22  It printed: ${function:-nothing}"
difference=$(diff "$sandbox/.before" "$sandbox/.after")
changed=$(grep -m 1 '^>' <<<"$difference")
[ -z "$changed" ] || fail "The list is right. But after show_shelf, a variable outside the function has a new value: ${changed#> }  Give the function a variable of its own."
gone=$(grep -m 1 '^<' <<<"$difference")
gone=${gone#< }
[ -z "$gone" ] || fail "The list is right. But if the script has a variable called ${gone%%=*}, it's gone after show_shelf. Give the function a variable of its own."
pass "The function gets what it needs, and leaves nothing behind."
