# shellcheck shell=bash
. /usr/local/lib/learnbash/check-lib.sh
cd "$LEARNER_HOME/logs" || fail "The folder ~/logs is gone. Press Reset to get it back."

if ! unchanged logs/shop.log; then
  [ ! -f shop.log.gz ] || fail "The current log, ~/logs/shop.log, was compressed too. The shop is still writing to it. Bring it back with: gunzip ~/logs/shop.log.gz"
  [ -f shop.log ] || fail "The current log, ~/logs/shop.log, is gone. Press Reset to get it back."
  fail "~/logs/shop.log has changed. Press Reset to get it back."
fi
for month in 07 08; do
  [ -f shop-2026-$month.log.gz ] || fail "~/logs/shop-2026-$month.log.gz was compressed already, and now it isn't there any more. It should stay like that."
done
done=0 left="" both=""
for month in 09 10 11; do
  file=shop-2026-$month.log
  if [ ! -f "$file.gz" ]; then
    [ -f "$file" ] || fail "~/logs/$file.gz doesn't exist, and the log of that month is gone. Press Reset to get it back."
    left=$file
  elif [ -f "$file" ]; then
    both=$file
  else
    done=$((done + 1))
  fi
done
[ -z "$left" ] || fail "$done of the 3 old logs are compressed. ~/logs/$left isn't yet."
[ -z "$both" ] || fail "~/logs/$both.gz is there, but the uncompressed $both as well. Together they take more space than before."
zcat shop-2026-{07,08,09,10,11}.log.gz 2> /dev/null | cmp -s - "$EXPECTED/old" ||
  fail "One of the compressed logs doesn't have the right contents any more. Press Reset and compress the old logs again."

cd "$LEARNER_HOME" || exit 1
[ -f order-7016.txt ] || fail "The old logs are compressed. What is missing now is ~/order-7016.txt, with every line about that order."
# The name of the log, or a line number, may be in front.
sed -E 's/^.*(2026-[0-9]{2}-[0-9]{2} [0-9]{2}:[0-9]{2} )/\1/; /^$/d' order-7016.txt | sort > "$EXPECTED/found"
other=$(grep -m 1 -v 7016 "$EXPECTED/found")
[ -z "$other" ] || fail "~/order-7016.txt has lines in it that aren't about order 7016, for example: ${other:0:70}"
found=$(uniq "$EXPECTED/found" | comm -12 - "$EXPECTED/order" | wc -l)
if ((found < 7)); then
  ((found == 0)) && fail "~/order-7016.txt has none of the lines about order 7016 in it."
  grep -q '^2026-12' "$EXPECTED/found" || fail "~/order-7016.txt has $found of the 7 lines about order 7016. The current log has some as well."
  fail "~/order-7016.txt has $found of the 7 lines about order 7016. The others are in compressed logs, where grep doesn't see them."
fi
(($(wc -l < "$EXPECTED/found") == 7)) || fail "~/order-7016.txt has some lines twice. Each of the 7 should be there once."
pass "Three more logs squeezed, and the whole story of order 7016 found without unpacking one of them."
