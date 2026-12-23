# shellcheck shell=bash
. /usr/local/lib/learnbash/check-lib.sh
need_script link.sh executable

# One run for all names: every output ends with a line "@".
# shellcheck disable=SC2016 # runs in the copy of the home folder
prepare='for n in "steel kettle.jpg" "set of 4 tea glasses.jpg" "rug  blue.jpg"; do ./link.sh "$n" 2>&1; echo @; done' \
  seconds=20 run_script link.sh bench.jpg
says=$out$'\n'${err:+$err$'\n'}
for name in "steel kettle.jpg" "set of 4 tea glasses.jpg" "rug  blue.jpg" bench.jpg; do
  call="./link.sh \"$name\"" right=https://shop.example/photos/${name// /%20}
  [ "$name" != bench.jpg ] || call="./link.sh bench.jpg"
  said=${says%%@*} said=${said%$'\n'} says=${says#*@$'\n'}
  photo=${said%%$'\n'*} link=${said#*$'\n'}
  [ "$photo" = "Photo: $name" ] ||
    fail "The first line of $call should show the name unchanged: Photo: $name  It says: ${photo:-nothing}"
  [ "$link" != "Link: https://shop.example/photos/${name/ /%20}" ] || [ "$link" = "Link: $right" ] ||
    fail "In $call, only the first space was replaced. The link is still broken: ${link#Link: }"
  [ "$said" = "Photo: $name"$'\n'"Link: $right" ] ||
    fail "The second line of $call should say: Link: $right  It says: ${link%%$'\n'*}"
done
pass "No spaces left in the links. The customers get to see their garden table."
