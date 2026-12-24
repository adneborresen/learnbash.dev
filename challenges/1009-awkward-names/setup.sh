# shellcheck shell=bash
. /usr/local/lib/learnbash/setup-lib.sh
cd "$LEARNER_HOME" || exit 1
mkdir -p sign-ups/{summer,"winter fairs"} "$EXPECTED"
# 11 sheets with 6 addresses each. Some people have signed up at several stalls. find lists the
# newest first here, so xargs reads the name with the apostrophe last and has a few results before.
awk '
  NR <= 11 { sheet[NR] = $0; next }
  { person[NR - 11] = $0 }
  END {
    n = NR - 11
    for (s = 1; s <= 11; s++) for (i = 0; i < 6; i++) {
      who = (s * 5 + i * (s % 3 + 1)) % n + 1
      print person[who] > ("sign-ups/" sheet[s])
      print person[who] > "/run/learnbash/expected/all"
    }
  }' <<'EOF'
summer/Farmers' market.txt
summer/Book fair in Bristol.txt
summer/Garden fair.txt
summer/pier.txt
winter fairs/Bath.txt
winter fairs/York (evening).txt
winter fairs/York.txt
online.txt
Leeds market.txt
Leeds market, day 2.txt
museum shop.txt
ada.k@post.example
adebayo@mail.example
anh.tran@post.example
bilal@home.example
birgit.s@mail.example
carmen@post.example
chidi.o@mail.example
dariusz@home.example
devika@mail.example
elif.y@post.example
fergus@home.example
giulia.m@mail.example
hana@post.example
ibrahim.d@mail.example
ines.c@home.example
jakub@post.example
johanna@mail.example
kwesi@home.example
lina.h@post.example
marisol@mail.example
mei.wong@home.example
nadia@post.example
olga.p@mail.example
paolo@home.example
rania@post.example
sven.a@mail.example
teresa@home.example
umar@post.example
wiktor@mail.example
yusra@home.example
zoltan@post.example
EOF
sort -u "$EXPECTED/all" > "$EXPECTED/addresses.txt"
# Has nothing to do with the sign-ups, but its name is a part of "Leeds market.txt".
printf 'Stall 14, Leeds market\nRent: 35.00 per day, paid until March\n' > market.txt
cp -a --parents sign-ups "$EXPECTED" # like keep, for all sheets at once
fix_owner
