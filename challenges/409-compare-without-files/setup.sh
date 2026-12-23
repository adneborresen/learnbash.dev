# shellcheck shell=bash
. /usr/local/lib/learnbash/setup-lib.sh
cd "$LEARNER_HOME" || exit 1
# Bash's <( ) hands out names in /dev/fd. Linux systems normally have it.
[ -e /dev/fd ] || ln -s /proc/self/fd /dev/fd

# Both lists have the same 41 articles, in different orders, and one that the other doesn't have.
awk '{ line[NR - 1] = $0 }
  END {
    for (i = 0; i < NR; i++) {
      a = line[i * 19 % NR]; b = line[(i * 31 + 5) % NR]
      if (a !~ /^LM-440/) print a > "website.txt"   # only in the warehouse
      if (b !~ /^LM-404/) print b > "warehouse.txt" # only on the website
    }
  }' <<'EOF'
BD-101 Pillow case, white
BD-102 Pillow case, blue
BD-110 Duvet cover, white
BD-111 Duvet cover, blue
BD-120 Wool blanket
BT-201 Hand towel
BT-202 Bath towel
BT-203 Bath mat
BT-210 Soap dish, oak
BT-211 Toothbrush cup, oak
KT-301 Chopping board, small
KT-302 Chopping board, large
KT-310 Bread knife
KT-311 Paring knife
KT-320 Mixing bowl, 2 litres
KT-321 Mixing bowl, 4 litres
KT-330 Tea towel, striped
KT-331 Oven glove
KT-340 Coffee grinder
KT-341 Coffee filter holder
KT-342 Tea pot, 1 litre
LM-401 Table lamp, brass
LM-402 Table lamp, black
LM-404 Reading lamp, brass
LM-410 Desk lamp, white
LM-411 Desk lamp, black
LM-420 Floor lamp, brass
LM-421 Floor lamp, black
LM-430 Lamp shade, linen
LM-440 Reading lamp, green
OF-501 Paper tray
OF-502 Pen holder
OF-503 Letter opener
OF-510 Notebook, lined
OF-511 Notebook, plain
OF-520 Wall calendar
OF-530 Bookends, pair
ST-601 Storage box, small
ST-602 Storage box, medium
ST-603 Storage box, large
ST-610 Laundry basket
ST-620 Coat hook, single
ST-630 Shoe rack
EOF
keep website.txt warehouse.txt
fix_owner
