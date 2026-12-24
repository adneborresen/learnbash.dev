# shellcheck shell=bash
. /usr/local/lib/learnbash/setup-lib.sh
cd "$LEARNER_HOME" || exit 1
# order;company;customer;tracking number;weight. Private customers have no company.
cat > shipments.txt <<'EOF'
20411;;Priya Raman;PX-4820-1907;1.2
20412;Hotel Fjordgata;Ingrid Moe;PX-4820-1915;8.4
20413;;Diego Alvarez;PX-4820-1923;0.6
20414;;Hannah Clarke;PX-4820-1931;2.0
20415;Berg, Holm & Co;Lars Holm;PX-4820-1949;12.5
20416;;Aisha Bello;PX-4820-1956;0.9
20417;Studio Kobayashi;Ren Kobayashi;PX-4820-1964;3.3
20418;;Matteo Greco;PX-4820-1972;1.1
20419;;Shanice Reid;PX-4820-1980;0.4
20420;Café Miroir;Camille Petit;PX-4820-1998;6.7
20421;;Andrzej Zielinski;PX-4820-2004;1.8
20422;;Leila Haddad;PX-4820-2012;2.6
20423;Oak Tree School;Maureen Doyle;PX-4820-2020;15.0
20424;;Tomas Horak;PX-4820-2038;0.7
20425;;Wei Zhang;PX-4820-2046;1.4
20426;Print, Paper & More;Sunita Patel;PX-4820-2053;4.9
20427;;Olivia Brandt;PX-4820-2061;0.5
20428;;Emeka Eze;PX-4820-2079;3.1
20429;Villa Aurora;Giulia Conti;PX-4820-2087;9.2
20430;;Nils Aaberg;PX-4820-2095;1.0
20431;;Rosa Jimenez;PX-4820-2103;2.2
20432;Lakeside Clinic;Daniel Osei;PX-4820-2111;5.8
20433;;Katya Morozova;PX-4820-2129;0.8
20434;;Finn Gallagher;PX-4820-2137;1.6
EOF
keep shipments.txt
for i in 1 2 3 4 5; do cut -d ';' -f "$i" shipments.txt > "$EXPECTED/field$i"; done
fix_owner
