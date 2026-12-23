# shellcheck shell=bash
. /usr/local/lib/learnbash/setup-lib.sh
cd "$LEARNER_HOME" || exit 1
# Names that contain each other (Ann Lee, Joann Lee), an empty line in the first list, customers
# with several orders in the second (one of them isn't in the first), no newline at its end.
cat > newsletter.txt <<'EOF'
Tomasz Nowak
Priya Raman
Ann Lee
Nikos Pappas
Mireille Petit
Sam Berg
Juan Garcia
Wanjiru Kamau

Teodora Ilieva
Li Na
Sean O'Brien
Oda Lindgren
Anna van der Meer
Jean-Luc Dubois
Ian McDonald
Bao Tran
Maria Santos
Hassan Ali
Grete Holm
EOF
cat > orders.txt <<'EOF'
Joann Lee
Oda Lindgren
Kofi Mensah
Sam Bergman
Bao Tran
Oda Lindgren
Hassan Alizadeh
Wanjiru Kamau
Amara Okafor
Sean O'Brien
Kofi Mensah
Priya Raman
Anna Meer
Kofi Mensah
Li Na
Juan Garcia Lopez
Tomasz Nowak
Priya Raman
Elif Demir
Oda Lindgren
EOF
printf 'Mireille Petit' >> orders.txt
keep newsletter.txt orders.txt
comm -12 <(sort -u newsletter.txt) <(sort -u orders.txt) > "$EXPECTED/both.txt"
fix_owner
