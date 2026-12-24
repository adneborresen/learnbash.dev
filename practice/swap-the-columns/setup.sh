# shellcheck shell=bash
. /usr/local/lib/learnbash/setup-lib.sh
cd "$LEARNER_HOME" || exit 1
cat > contacts.txt <<'EOF'
Okafor, Amara
Berg & Sons
Petit, Mireille
van der Meer, Anna
Harbour Paper
Nowak, Tomasz
Kamau, Wanjiru
O'Brien, Sean
Tran, Bao
Kim, Ji-woo
Santos Silva, Maria Clara
Kowalski Print
Lindgren, Oda
Pappas, Nikos
de la Cruz, Juan
Nilgiri Tea Estate
Raman, Priya
Dubois, Jean-Luc
Ilieva, Teodora
Berg, Sam
Smith-Jones, Mary Ann
Garcia, Ana
Thistle Wool Ltd.
Li, Na
McDonald, Ian
Garcia, Juan
EOF
keep contacts.txt
sed -E 's/(.*), (.*)/\2 \1/' contacts.txt > "$EXPECTED/labels.txt"
fix_owner
