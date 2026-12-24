# shellcheck shell=bash
. /usr/local/lib/learnbash/setup-lib.sh
cd "$LEARNER_HOME" || exit 1
# 40 things, 17 of them in hall A, and 7 of these are worth 1500 or more: one exactly 1500.
# As text, 950 or 280 are more than 1500, and 10400 and 14900 are less.
cat > inventory.txt <<'EOF'
Forklift;Hall A;2019;10400
Label printer;Packing;2021;1450
Label printer;Hall A;2020;1450
Coffee machine;Kitchen;2022;780
Packing table, 3 m;Packing;2018;620
Shelf system 3000;Hall A;2018;2600
Shelf system 3000;Hall B;2018;2600
Desk with drawers;Office;2016;340
Camera, entrance;Hall A;2023;950
Heat pump for Hall A;Cellar;2017;8900
Electric pallet truck;Hall A;2022;3150
Pallet truck;Hall A;2014;280
Pallet truck;Hall B;2014;280
Server;Office;2023;4200
Scale, up to 2000 kg;Hall A;2020;1500
Scale, up to 30 kg;Packing;2020;190
Van;Yard;2021;18700
Bike with trailer;Yard;2023;2350
Stretch wrapper;Hall A;2021;1899
Stretch wrapper;Hall A2;2021;1899
Ladder, 12 steps;Hall A;2015;210
Conveyor belt;Hall A2;2022;14900
Conveyor belt;Hall A;2022;14900
Photo lamps;Studio;2019;1530
Camera and lenses;Studio;2020;3900
Workbench;Hall A;2012;820
Compressor;Hall A;2016;1499
Fire extinguishers;Hall A;2023;95
Meeting table;Office;2017;1600
Projector;Meeting room;2018;890
Fan, 1500 watt;Hall A;2019;75
Steel gate;Hall A;2010;5200
Cash register;Shop;2022;1750
Shop window display;Shop;2024;2900
Dishwasher;Kitchen;2021;560
Hand scanner, set of 5;Hall A;2024;1250
Sorting shelf;Hall B;2015;1500
Box of cables;Hall A;2011;15
Rack for Hall A keys;Office;2013;35
Air conditioner;Hall B;2023;2100
EOF
keep inventory.txt
awk -F ';' '$2 == "Hall A" && $4 >= 1500' inventory.txt > "$EXPECTED/damage.txt"
fix_owner
