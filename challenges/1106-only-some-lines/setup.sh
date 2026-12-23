# shellcheck shell=bash
. /usr/local/lib/learnbash/setup-lib.sh
cd "$LEARNER_HOME" || exit 1
# The agenda is on lines 4 to 9. 6 lines begin with INTERNAL, 3 more only mention the word.
cat > minutes.txt <<'EOF'
Minutes of the staff meeting
Thursday, 3 December, 16:00, in the meeting room

1. Opening hours at the end of the year
2. Deliveries to the back door
3. New floor in hall A
4. Cleaning
5. Stocktaking
6. Anything else

1. Opening hours at the end of the year
24 December: open from 9 to 13. 31 December: closed.
Zeynep puts the sign on the door and changes the website.
INTERNAL: Whoever works on the 24th gets a day off in January.

2. Deliveries to the back door
The ramp is steep and gets icy. Until March, please deliver to the front door.
Matteo spreads salt every morning before 7.
INTERNAL: The courier is late three days out of five. Ask two others for a price.
INTERNATIONAL parcels are collected on Wednesdays, no longer on Tuesdays.

3. New floor in hall A
The work begins on 11 January and takes a week. Hall A is closed during that time.
All shelves move to hall B. We need helpers on Saturday the 9th.
INTERNAL: The offer was 14,200 euros. Anh tries to get it below 13,000.
INTERNAL: Helpers are paid as for a Sunday.

4. Cleaning
The kitchen is now cleaned on Mondays and Thursdays.
Folders marked INTERNAL are not waste paper, please leave them on the desk.
The new mop is in the cupboard beside the lift.
INTERNAL: The key to the office went missing again. Change the lock?

5. Stocktaking
Saturday, 2 January, from 8 o'clock. Lunch is on the shop.
Everybody gets a list of shelves, a pencil and a hall.
The counting lists have the title INTERNAL STOCK LIST, that is correct.

6. Anything else
Rahul has found a grey scarf in the van.
INTERNAL: Mrs Demir retires in April. We collect for a present, not a word to her.
The next meeting is on Thursday, 7 January.
For the version of these minutes with the remarks marked INTERNAL, ask Gwen.
EOF
keep minutes.txt
grep -v '^INTERNAL' minutes.txt > "$EXPECTED/public.txt"
head -n 9 minutes.txt | tail -n 6 > "$EXPECTED/agenda.txt"
fix_owner
