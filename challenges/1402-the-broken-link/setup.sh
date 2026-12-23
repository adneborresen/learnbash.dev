# shellcheck shell=bash
. /usr/local/lib/learnbash/setup-lib.sh
cd "$LEARNER_HOME" || exit 1
mkdir -p studio/{garden,lamps,old,tableware,textiles} website/pictures/newsletter "$EXPECTED"
for picture in garden/{bird-house,watering-can} lamps/{candles,desk-lamp,lantern,paper-lamp} old/{candles-by-the-window,vase-2025} \
  tableware/{bowl-set,mug-grey,mug-red,teapot-blue,teapot-green} textiles/{cushion,tea-towels,wool-blanket,wool-scarf}; do
  echo "This stands for a picture: ${picture##*/}" > "studio/$picture.jpg"
done
echo "<img src=pictures/front-1.jpg> <img src=pictures/front-2.jpg> ..." > website/index.html
echo "This stands for a picture: our logo" > website/pictures/logo.jpg

# The link, where it led before the clean-up, and where its picture is now (if that is another place).
while read -r link before now; do
  ln -s "$LEARNER_HOME/studio/$before.jpg" "website/pictures/$link.jpg"
  if [ -n "$now" ]; then echo "$link.jpg $now.jpg" >&3; else echo "$link.jpg $before.jpg" >&4; fi
done 3> "$EXPECTED/broken" 4> "$EXPECTED/healthy" <<'EOF'
front-1 lamps/paper-lamp
front-2 old/candles-by-the-window
front-3 tableware/mug-red
front-4 autumn/wool-blanket textiles/wool-blanket
front-5 garden/watering-can
front-6 textiles/cushion
sale-1 tableware/bowl-set
sale-2 kitchen/teapot-green tableware/teapot-green
sale-3 textiles/tea-towels
sale-4 lamps/desk-lamp
sale-5 old/vase-2025
newsletter/left autumn/lantern lamps/lantern
newsletter/right garden/bird-house
newsletter/top tableware/mug-grey
EOF
keep studio
fix_owner
