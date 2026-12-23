# shellcheck shell=bash
. /usr/local/lib/learnbash/setup-lib.sh
cd "$LEARNER_HOME" || exit 1
cat > orders.txt <<'EOF'
5201;standard;Mei Chen;Rotterdam
5202;express;Amadou Diallo;Lille
5203;standard;Katarina Novak;Brno
5204;standard;Diego Fuentes;Valencia
5205;express;Siobhan Kelly;Galway
5206;standard;Haruto Sato;Osaka
5207;standard;Fatima Zahra;Rabat
5208;standard;Oskar Nilsson;Malmo
5209;express;Leilani Kahale;Hilo
5210;standard;Pooja Iyer;Chennai
5211;standard;Marco Conti;Bologna
EOF
keep orders.txt
{ echo "EXPRESS TODAY"; grep express orders.txt; echo "ALL ORDERS"; } > "$EXPECTED/start"
fix_owner
