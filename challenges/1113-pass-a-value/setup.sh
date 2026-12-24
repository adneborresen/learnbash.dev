# shellcheck shell=bash
. /usr/local/lib/learnbash/setup-lib.sh
cd "$LEARNER_HOME" || exit 1
# Newport and Newport Pagnell are two towns, and some customers have a town in their name.
cat > deliveries.txt <<'EOF'
7101;Café Aurora;Leeds;2
7102;Hotel Meridian;Newport;5
7103;York Fruit Market;Hull;1
7104;Dr Banerjee;York;1
7105;Green Street School;Milton Keynes;12
7106;Leeds Road Garage;Newport Pagnell;3
7107;Marta Kowalczyk;Leeds;1
7108;Farm Shop Whitfield;York;4
7109;Library;Newport;2
7110;Sun & Moon Yoga;Leeds;6
7111;Osman Tailors;Hull;2
7112;Ravi Patel;Newport Pagnell;1
7113;Newport Boats;Hull;8
7114;Studio Nakamura;Milton Keynes;3
7115;Mrs Adebayo;York;2
7116;The Old Mill;Newport;1
7117;Cinema Royal;Leeds;4
7118;Bike Kitchen;Milton Keynes;2
7119;Hull Fashion;York;7
7120;Sofia Marchetti;Hull;1
EOF
cat > stops.sh <<'EOF'
#!/bin/bash
# Prints the deliveries for one town, for example: ./stops.sh Leeds
awk -F ';' '$3 == "$1"' ~/deliveries.txt
EOF
chmod 755 stops.sh
keep deliveries.txt
fix_owner
