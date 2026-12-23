# shellcheck shell=bash
. /usr/local/lib/learnbash/setup-lib.sh
cd "$LEARNER_HOME" || exit 1
# "Name Day Gifts" is a customer: removing every line with "Name" loses it.
cat > addresses.txt <<'EOF'
Name;Street;City
Amara Okafor;12 Mill Lane;Bristol
Henrik Dahl;Storgata 48;Bergen
Lucía Ferrer;Calle Luna 7;Sevilla
Tom Whitaker;3 Quay Street;Hull
Yuki Tanaka;88 Park Road;Leeds
Name Day Gifts;41 High Street;York
Fatima Zahra Idrissi;5 rue des Roses;Lille
Piotr Nowak;ul. Długa 19;Gdańsk
Grace Mbeki;27 Station Road;Derby
Oskar Lindqvist;Storgatan 5;Uppsala
Mei-Ling Chen;9 Harbour View;Cardiff
Declan Byrne;60 Bridge Street;Cork
Anika Rao;14 Orchard Close;Leicester
Jonas Weber;Lindenweg 3;Kassel
Sofia Rossi;Via Verdi 22;Torino
Kwame Boateng;71 Church Lane;Luton
Ines Carvalho;Rua do Sol 16;Porto
Noor de Vries;Kerkstraat 101;Utrecht
Liam Fraser;2 Castle Wynd;Stirling
Zeynep Kaya;33 Green Lane;Reading
Marek Svoboda;Dlouhá 8;Brno
Ruth Goldberg;18 Elm Grove;Brighton
Tane Walker;6 Ferry Road;Dundee
Elena Popescu;55 Market Square;Oxford
EOF
keep addresses.txt
tail -n +2 addresses.txt > "$EXPECTED/labels.txt"
fix_owner
