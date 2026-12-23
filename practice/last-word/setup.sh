# shellcheck shell=bash
. /usr/local/lib/learnbash/setup-lib.sh
cd "$LEARNER_HOME" || exit 1
# "~" stands for a space at the end of a line, which editors like to remove.
tr '~' ' ' > packed.txt <<'EOF'
20411 two boxes, packed by Nikos
20412 one box, packed by Teodora
20413 fragile! Three boxes. Packed by Jean-Luc
20414 gift Sam
20415 gift Sam
20416 one box, packed by Teodora~
20417 one box, packed by Teodora
20418 bubble wrap is finished  O'Brien
20419 one box Nikos
Bao
20421 very heavy, two people: Nikos and Sam
20422 one box, packed by Teodora
20423 returned by the customer, packed again by Jean-Luc~~
20424 two boxes O'Brien
20425 one box, gift, with a card for Priya, packed by Bao
20426 one box  Wanjiru
20427 one box  Wanjiru
Sam~
20429 fragile! Packed by Jean-Luc
20430 one box, packed by Nikos
20431 three boxes, packed by Teodora
20432 half empty, sorry - Bao
20433 one box O'Brien
20434 gift Wanjiru
20435 for the shop in Sam Street, packed by Nikos
20436 one box Sam
20437 one box, packed by Teodora~
20438 two boxes, packed by Teodora
20439 one box  Wanjiru~
20440 last one for today Jean-Luc
EOF
keep packed.txt
awk '{ print $NF }' packed.txt > "$EXPECTED/packers.txt"
fix_owner
