# shellcheck shell=bash
. /usr/local/lib/learnbash/setup-lib.sh
cd "$LEARNER_HOME" || exit 1
cat > refunds.sh <<'EOF'
#!/bin/bash
# Pays refunds back. Reads the requests from its input, one per line: order;amount;name
# (This one is a rehearsal: no money moves.)
while IFS=';' read -r order amount name; do
  case $order in
    [0-9][0-9][0-9][0-9]) echo "order $order: $amount paid back to $name" ;;
    *) echo "order $order: no such order, nothing paid to $name" >&2 ;;
  esac
done
EOF
chmod 755 refunds.sh
cat > requests.txt <<'EOF'
5117;23.50;Aisha Bello
5120;9.90;Henrik Dahl
512;64.90;Lucia Romero
5133;32.00;Minh Tran
5140;17.60;Greta Vogel
51444;12.40;Samuel Osei
5151;39.00;Ines Carvalho
S158;45.30;Yusuf Demir
5160;8.90;Anya Petrova
EOF
cat > night.log <<'EOF'
--- 15 October ---
order 5021: 14.90 paid back to Noor Haddad
order 502: no such order, nothing paid to Jakub Zielinski
order 5034: 52.00 paid back to Camille Moreau
--- 16 October ---
order 5078: 27.40 paid back to Kenji Mori
order 5083: 11.20 paid back to Olivia Brown
order 50844: no such order, nothing paid to Pedro Alves
EOF
keep refunds.sh requests.txt night.log
bash refunds.sh < requests.txt > "$EXPECTED/results" 2> "$EXPECTED/errors"
{ echo "--- 17 October ---"; bash refunds.sh < requests.txt; } > "$EXPECTED/tonight" 2>&1
fix_owner
