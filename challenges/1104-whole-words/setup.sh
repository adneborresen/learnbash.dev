# shellcheck shell=bash
. /usr/local/lib/learnbash/setup-lib.sh
cd "$LEARNER_HOME" || exit 1
# 60 calls. The word Li is on 14 of them, twice on one. 23 more only have Li at the start of
# a longer word. With a space on both sides, Li is on 7.
cat > calls.txt <<'EOF'
Mon 08:51 Liam from the print shop, the flyers are ready
Mon 09:04 Customer in Lisbon, parcel arrived without the lid
Mon 09:12 Ms Li asks for 40 bath towels, please call back
Mon 09:30 How long is the guarantee on the desk lamp?
Mon 09:47 Mr Haugen wants to change his address
Mon 10:05 Linh is ill today, Tariq takes her shift
Mon 10:20 Lights in hall B are off again, electrician comes at 2
Mon 11:02 Missed call from Ms Li. No message
Mon 11:15 Is the oak board safe for the dishwasher?
Mon 13:08 Ms Lindqvist, about the invoice for the chairs
Mon 13:40 Courier: van has a flat tyre, one hour late
Mon 14:22 Li again: where are the towels?
Mon 15:10 Limoges plates, one arrived broken, photo by mail
Mon 16:45 Wrong number
Tue 08:58 Lidia from accounting needs the receipts for May
Tue 09:20 Please call Ms Li, she is in a meeting until 3
Tue 09:33 Do we deliver to the islands?
Tue 09:51 Customer in Lille, delivered to a neighbour
Tue 10:14 Li's order from March is still not complete
Tue 10:40 Mr Osei, thanks for the quick repair
Tue 11:05 Linen tablecloth, can it be washed at 60?
Tue 11:31 School in Bergen asks for a discount
Tue 13:15 List of the new prices, who has it?
Tue 13:55 Reception of the Grand Hotel, for Ms Li
Tue 14:10 Liverpool shop: do we take back opened boxes?
Tue 14:36 Watering can leaks, sent her a new one
Tue 15:20 Lina from the bank, about the card reader
Tue 16:02 Radio station, would like an interview
Wed 09:01 Ms Li and Mr Lindqvist will visit the showroom on Friday
Wed 09:25 Mr Adeyemi, two receipts are missing
Wed 09:48 Lime tree, how often does it need water?
Wed 10:12 Invoice 2044 goes to Li (hotels), not to her assistant
Wed 10:30 Is there somewhere to park in front of the shop?
Wed 11:11 Lily asks if her brother left his umbrella here
Wed 11:40 Customer in Lima, customs wants an invoice
Wed 13:05 Assistant of Ms Li: can we deliver before 8?
Wed 13:32 Gift card with 0 euros on it, Jelena is on it
Wed 14:00 Lifetime guarantee on the pans, is that true?
Wed 14:18 Mr Tan, his kettle whistles too loud
Wed 15:44 Parcel labelled "Li" came back, nobody at the reception
Wed 16:20 Teacup set, does it fit into a gift box?
Thu 08:55 Lisbon again, the lid has arrived, all is well
Thu 09:10 Cleaning company comes on Saturday
Thu 09:36 Ms Li, then her assistant, then Ms Li again: towels!
Thu 10:02 Lion figure for the garden, is it for outdoors?
Thu 10:28 Do we buy back old furniture?
Thu 11:17 Courier could not find Ms Li at the Lindenhof
Thu 11:50 Mr Haugen, address was wrong, now it is right
Thu 13:20 Library: 12 reading lamps, wants an offer
Thu 13:58 Ms Li wants the catalogue for hotels
Thu 14:25 How do I get wax out of a tablecloth?
Thu 15:03 Lines on the new mugs, is that a fault or the pattern?
Thu 16:10 Newspaper, about the advert
Fri 08:47 Linda, wants to work here in summer
Fri 09:15 Is the shop open on Monday?
Fri 09:52 Lift in hall A is stuck between the floors
Fri 10:33 Li: thank you, all towels are there
Fri 11:08 Ms Pretorius asks for the size of the rug
Fri 11:45 Limited edition mug, are there any left?
Fri 13:30 Wrong number again
EOF
fix_owner
