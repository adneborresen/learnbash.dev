# shellcheck shell=bash
. /usr/local/lib/learnbash/setup-lib.sh
cd "$LEARNER_HOME" || exit 1
mkdir bin plans
cat > bin/rota <<'EOF'
#!/bin/bash
# Prints who works in your team this week. Reads the team from the variable TEAM.
if [ -z "$TEAM" ]; then
  echo "rota: the variable TEAM is not set"
  exit 1
fi
grep "^$TEAM: " ~/rota.txt || echo "rota: there is no team called \"$TEAM\""
EOF
cat > bin/open-orders <<'EOF'
#!/bin/bash
# Prints the number of open orders.
wc -l < ~/orders.txt
EOF
chmod 755 bin/rota bin/open-orders
cat > rota.txt <<'EOF'
Early shift: Sofia, Emeka, Hana
Late shift: Tomasz, Leila, Mateo
Night shift: Kwame, Ingrid, Yusuf
EOF
printf '%s\n' "20518 teapot" "20521 blue mug" "20522 sugar bowl" "20530 blue mug" > orders.txt
cat > stock.txt <<'EOF'
140 blue mug
12 teapot
9 milk jug
100 saucer
33 sugar bowl
250 paper bag
7 tea towel
58 egg cup
21 cake stand
1020 bubble wrap
EOF
# One cp instead of `keep`: every process is slow to start in the emulator.
mkdir -p "$EXPECTED"
cp --parents .bashrc bin/rota bin/open-orders rota.txt stock.txt "$EXPECTED/"
fix_owner
