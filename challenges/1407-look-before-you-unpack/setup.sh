# shellcheck shell=bash
. /usr/local/lib/learnbash/setup-lib.sh
cd "$LEARNER_HOME" || exit 1
mkdir -p downloads fair "$EXPECTED/pack"/{forms,logos}

# What the organisers have packed, without a folder around it.
cd "$EXPECTED/pack" || exit 1
printf 'Welcome to the spring fair!\nPlease send back both forms by 1 March.\n' > README.txt
printf 'STAND 4 m   380.00\nSTAND 6 m   520.00\nTable        18.00\nChair         6.00\n' > prices.txt
printf 'Organisers: print the badges\nOrganisers: order the tents\n' > todo.txt
printf 'Hall 2\n\n[ 14 ][ 15 ][ 16 ]\n[ your stand: 15 ]\n' > hall-plan.txt
printf 'Electricity: yes / no\nHow many sockets:\n' > forms/electricity.txt
printf 'Parking: yes / no\nNumber plate:\n' > forms/parking.txt
printf '<svg><circle cx="50" cy="50" r="40"/></svg>\n' > logos/fair.svg
printf '<svg><circle cx="5" cy="5" r="4"/></svg>\n' > logos/fair-small.svg
tar --sort=name --mtime='2026-12-18 16:20' --owner=fair:1200 --group=fair:1200 -czf "$LEARNER_HOME/downloads/fair-pack.tar.gz" -- *

# Your own files, some with the same names.
cd "$LEARNER_HOME" || exit 1
printf 'mug      8.50\nteapot  24.00\ncandle   4.20\n' > prices.txt
printf 'Mon  order boxes\nTue  call Hoa about the catalogue\n' > todo.txt
printf 'mug      7.00\nteapot  20.00\ncandle   3.50\n(fair prices, agreed with Baraka)\n' > fair/prices.txt
printf 'Stand 15, near the entrance.\nTwo people on each day.\n' > fair/notes.txt
keep prices.txt todo.txt fair/prices.txt fair/notes.txt
fix_owner
