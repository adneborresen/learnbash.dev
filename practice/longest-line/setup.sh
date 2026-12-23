# shellcheck shell=bash
. /usr/local/lib/learnbash/setup-lib.sh
cd "$LEARNER_HOME" || exit 1
# 160 lines. Line 127 is the longest with 102 characters. Line 38 has 99, which is "more" as text,
# and more words.
# Blank lines between the groups, so counting only the others gives another number.
awk 'BEGIN {
  srand(11)
  things = split("Enamel mug|Bamboo tray|Desk lamp|Wool blanket|Glass jar|Door mat|Oak shelf|Tea towel|Wall clock|Linen apron|Cork board|Picture frame", thing, "|")
  colours = split("white|dark green|pale blue|natural|charcoal grey|mustard yellow", colour, "|")
  extras = split("made in Portugal|safe in the dishwasher|with a two-year guarantee|packed without plastic|for indoor use only|a gift for almost everyone", extra, "|")
  for (n = 1; n <= 160; n++) {
    if (n == 127) line = "Storage basket, charcoal grey, handwoven water-hyacinth, foldable, with removable cotton-canvas lining"
    else if (n == 38) line = "Tea pot, 1 l, for one or two, as it is not big, but it is hot in no time, and it is easy on the eye"
    else if (n % 20 == 0) line = ""
    else {
      line = thing[1 + int(rand() * things)] ", " colour[1 + int(rand() * colours)]
      first = int(rand() * extras)
      for (i = int(rand() * 3); i > 0; i--) line = line ", " extra[1 + (first + i) % extras]
    }
    print line
  }
}' > descriptions.txt
fix_owner
