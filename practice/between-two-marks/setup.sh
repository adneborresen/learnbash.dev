# shellcheck shell=bash
. /usr/local/lib/learnbash/setup-lib.sh
cd "$LEARNER_HOME" || exit 1
cat > export.log <<'EOF'
[08:00:01] newsletter 4.2 started
[08:00:01] text of a draft: from BEGIN to END
[08:00:02] draft 31, 9 lines
BEGIN
Dear customers,

WEEKEND SALE
From Friday to Sunday, all mugs cost half the price:

  * Oda, white and blue
  * Fjord, only grey

END OF SUMMER, START OF TEA
END
[08:00:02] draft 31 saved
[08:00:03] warning: draft 32 is empty, skipped
[08:00:04] draft 33, 6 lines
BEGIN
BEGIN THE DAY WITH A NEW CUP
  Our breakfast set is back.

[picture: breakfast.jpg]
Order before the 14th and get it by the
WEEKEND
END
[08:00:04] draft 33 saved
Total: 2 drafts
[08:00:05] draft 34, 2 lines
BEGIN
Thank you for a wonderful year.
See you in January!
END
[08:00:05] draft 34 saved
[08:00:06] newsletter 4.2 finished
EOF
keep export.log
cat > "$EXPECTED/drafts.txt" <<'EOF'
Dear customers,

WEEKEND SALE
From Friday to Sunday, all mugs cost half the price:

  * Oda, white and blue
  * Fjord, only grey

END OF SUMMER, START OF TEA
BEGIN THE DAY WITH A NEW CUP
  Our breakfast set is back.

[picture: breakfast.jpg]
Order before the 14th and get it by the
WEEKEND
Thank you for a wonderful year.
See you in January!
EOF
fix_owner
