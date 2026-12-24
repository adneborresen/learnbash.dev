# shellcheck shell=bash
. /usr/local/lib/learnbash/setup-lib.sh
cd "$LEARNER_HOME" || exit 1
# type;order;note;state. Some notes contain RETURN or OPEN, also next to a separator.
cat > helpdesk.txt <<'EOF'
QUESTION;20398;When will my parcel arrive?;CLOSED
RETURN;20371;Mirror arrived broken;CLOSED
QUESTION;20402;Can I RETURN a gift without the box?;CLOSED
RETURN;20385;Wrong size;OPEN
ADDRESS;20411;New street number is 48;CLOSED
QUESTION;20407;OPEN on Sundays?;CLOSED
RETURN;20390;Changed my mind;CLOSED
QUESTION;20413;Is the bamboo shelf coming back?;OPEN
ADDRESS;20416;Leave it with the neighbour;CLOSED
QUESTION;20395;Did you get my RETURN;CLOSED
RETURN;20404;Box was OPEN, two cups missing;CLOSED
QUESTION;20418;Invoice for my company, please;OPEN
ADDRESS;20420;OPEN the gate and ring twice;CLOSED
RETURN;20399;Colour looks different;OPEN
QUESTION;20409;Where do I print a RETURN label?;OPEN
RETURN;20412;Ordered two by mistake;CLOSED
QUESTION;20421;Do you ship to Iceland?;CLOSED
ADDRESS;20425;Moved to Ghent last week;OPEN
QUESTION;20423;Your web page says the shop is OPEN;CLOSED
RETURN;20414;Too heavy for the wall;OPEN
QUESTION;20427;How do I clean the wool blanket?;CLOSED
ADDRESS;20430;RETURN to sender if nobody is home;CLOSED
RETURN;20419;Lamp does not switch on;CLOSED
QUESTION;20431;Is there a discount for schools?;OPEN
QUESTION;20433;Shop was not OPEN at nine;CLOSED
RETURN;20422;Gift, already had one;CLOSED
EOF
keep helpdesk.txt
grep '^RETURN' helpdesk.txt > "$EXPECTED/returns.txt"
grep 'OPEN$' helpdesk.txt > "$EXPECTED/open.txt"
fix_owner
