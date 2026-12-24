# shellcheck shell=bash
. /usr/local/lib/learnbash/setup-lib.sh
cd "$LEARNER_HOME" || exit 1
mkdir parcels bike
card() { printf 'to: %s\nsize: %s\nnote: %s\n' "$2" "$3" "$4" > "parcels/$1.txt"; }
card 2101 "Farah Aziz, 4 Mill Lane" small "ring twice"
card 2102 "Garden Cafe, 1 River Street" large "folding table, two people"
card 2103 "Pavel Novak, 27 High Street" small "with a large bow, it's a present"
card 2104 "Ngozi Bello, 9 Station Road" small "leave it with the neighbour"
card 2105 "Hotel Astoria, 2 Park Square" large "back entrance"
card 2106 "Liv Hansen, 13 Mill Lane" small "none"
card 2107 "Mateo Ruiz, 5 High Street" small "after 4 pm"
cat > load-bike.sh <<'EOF'
#!/bin/bash
# ./load-bike.sh NUMBER
for card in ~/parcels/*.txt; do
  mv "$card" ~/bike/
done
EOF
chmod 755 load-bike.sh
fix_owner
