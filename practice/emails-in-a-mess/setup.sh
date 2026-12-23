# shellcheck shell=bash
. /usr/local/lib/learnbash/setup-lib.sh
cd "$LEARNER_HOME" || exit 1
mkdir -p notes/customers "notes/suppliers/old ones"
cat > notes/todo.txt <<'EOF'
- call the printer about the flyers (or write: hello@kowalski-print.example)
- ask @priya for the photos of the new mugs
- order 40 boxes @ 1.20 each, write to orders@harbour-paper.example.
- Newsletter: send a test to Priya.Nair@shop.example and tomasz@shop.example
EOF
cat > notes/christmas-party.txt <<'EOF'
Coming: priya.nair@shop.example, nikos@shop.example,mei_lin@shop.example
Not coming: tomasz@shop.example (back on 4 January)
Room: booked by phone. Food: <kitchen@old-mill.example>
EOF
cat > notes/customers/complaints.txt <<'EOF'
2026-03-02 "Ada Lovelace" <ada.lovelace@post.fjord.example> cup broken, sent a new one
2026-03-09 Sam Okafor, sam@okafor.example. Wrong colour.
2026-04-17 ADA.LOVELACE@POST.FJORD.EXAMPLE again, second cup. Told nikos@shop.example!
2026-05-20 No address, the customer called. Meet @ the station at 5.30
2026-06-01 [mailto:j.berg-hansen+shop@north.example] parcel lost
EOF
cat > notes/customers/newsletter.txt <<'EOF'
Please take these off the list:
Sam.O@fjord.example;sam@okafor.example;2nd-hand@market24.example
EOF
cat > "notes/suppliers/who is who.txt" <<'EOF'
Oda Ceramics: oda@oda-ceramics.example (mugs), invoices only to billing@oda-ceramics.example
Kowalski Print: Hello@Kowalski-Print.example
Harbour Paper: orders@harbour-paper.example, in a hurry orders+urgent@harbour-paper.example
EOF
# No newline at the end.
printf 'Santos Linen closed in 2024. Ask for the archive: archive@santos.linen.example' > "notes/suppliers/old ones/santos.txt"
keep notes
cat > "$EXPECTED/addresses.txt" <<'EOF'
2nd-hand@market24.example
ada.lovelace@post.fjord.example
archive@santos.linen.example
billing@oda-ceramics.example
hello@kowalski-print.example
j.berg-hansen+shop@north.example
kitchen@old-mill.example
mei_lin@shop.example
nikos@shop.example
oda@oda-ceramics.example
orders+urgent@harbour-paper.example
orders@harbour-paper.example
priya.nair@shop.example
sam.o@fjord.example
sam@okafor.example
tomasz@shop.example
EOF
fix_owner
