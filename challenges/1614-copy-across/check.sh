# shellcheck shell=bash
. /usr/local/lib/learnbash/check-lib.sh
there=/home/shop
{ cmp -s "$EXPECTED/lamps.html" "$LEARNER_HOME/lamps.html" && diff -rq "$EXPECTED/pictures" "$LEARNER_HOME/pictures" > /dev/null; } ||
  fail "The originals in your home folder have changed: ~/lamps.html or ~/pictures. Press Reset to get them back."

# Without the colon, scp makes a copy on this machine.
for name in web01 shop@web01; do
  [ ! -e "$LEARNER_HOME/$name" ] || fail "There is a file ~/$name on this machine now. Without a colon after the name, scp doesn't know that you mean a server. Delete it and try again."
done

{ [ -e "$there/www/index.html" ] && [ -e "$there/www/pictures/mugs.jpg" ]; } || fail "On web01, the front page or the picture of the mugs is gone. Press Reset to get them back."
if ! cmp -s "$EXPECTED/lamps.html" "$there/www/lamps.html"; then
  [ ! -e "$there/lamps.html" ] || fail "lamps.html is on web01, but in the home folder of shop. It should be in the folder www there."
  [ ! -e "$there/www/lamps.html" ] || fail "There is a www/lamps.html on web01, but it isn't the same as yours here."
  fail "There is no lamps.html in the folder www on web01 yet."
fi
[ ! -e "$there/www/pictures/pictures" ] || fail "The pictures are one folder too deep: www/pictures/pictures on web01. Remove that folder there with ssh, and copy again."
arrived=0
for i in 1 2 3 4 5 6; do cmp -s "$EXPECTED/pictures/lamp-$i.jpg" "$there/www/pictures/lamp-$i.jpg" && arrived=$((arrived + 1)); done
if [ "$arrived" != 6 ]; then
  [ ! -e "$there/www/lamp-1.jpg" ] || fail "The pictures are directly in www on web01. They should be in the folder www/pictures."
  [ ! -e "$there/pictures" ] || fail "The folder pictures is on web01, but in the home folder of shop. It should be in the folder www there."
  fail "$arrived of 6 pictures of lamps are in www/pictures on web01."
fi
if ! same_text "$LEARNER_HOME/visitors.csv" "$EXPECTED/visitors.csv"; then
  [ -e "$there/reports/visitors.csv" ] || fail "reports/visitors.csv is gone from web01. Press Reset to get it back."
  [ ! -e "$LEARNER_HOME/visitors.csv" ] || fail "~/visitors.csv isn't the same as reports/visitors.csv on web01."
  fail "The page and the pictures are on web01. Wilhelmina's list is still missing here: there is no ~/visitors.csv."
fi
cmp -s "$there/reports/visitors.csv" "$EXPECTED/visitors.csv" || fail "reports/visitors.csv on web01 has changed or is gone. Press Reset to get it back, and only copy it."
pass "The lamps are on web01, and Wilhelmina has her list."
