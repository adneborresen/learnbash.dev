# shellcheck shell=bash
. /usr/local/lib/learnbash/check-lib.sh
file=$LEARNER_HOME/website/texts.txt old=$EXPECTED/website/texts.txt new=$EXPECTED/new.txt
again="Put the original back (or press Reset) before you try again."
[ -f "$file" ] || fail "~/website/texts.txt is gone. The website needs a file with exactly this name."
[ -s "$file" ] || fail "~/website/texts.txt is empty. If you send the output of sed into the file it is reading, the shell empties it first. Press Reset to get it back."

if ! same_text "$file" "$new"; then
  if cmp -s "$file" "$old"; then
    [ ! -f "$file.bak" ] || fail "There is a texts.txt.bak now, but ~/website/texts.txt still says the same as before. Either the pattern fits nowhere in it, or sed has only printed the result."
    fail "~/website/texts.txt hasn't changed yet. Without an extra option, sed only prints the result."
  fi
  if line=$(grep -m 1 'over 50 EUR' "$file"); then
    # Another sed -i.bak would replace the backup with the half-changed file.
    cmp -s "$file.bak" "$old" || again=""
    fail "~/website/texts.txt still has the old amount on $(grep -c 'over 50 EUR' "$file") of the 11 lines, for example: $line  $again"
  fi
  line=$(grep -vxFf "$new" "$file" | head -n 1)
  [ -z "$line" ] || fail "Something else has changed in ~/website/texts.txt as well: $line  $again"
  fail "~/website/texts.txt should have all lines of the original in the same order. Some are missing or have moved. $again"
fi

if [ ! -f "$file.bak" ]; then
  line=$(find "$LEARNER_HOME" -name 'texts*' ! -path "$file" | head -n 1)
  [ -z "$line" ] || fail "The new amount is in the file. The original should be beside it as texts.txt.bak, but you have it as ~${line#"$LEARNER_HOME"}."
  fail "The new amount is in the file. But there is no original beside it with the name texts.txt.bak. Press Reset and keep one this time."
fi
cmp -s "$file.bak" "$old" && pass "11 lines say 60 euros now, and if Kerstin has to go back, the original is beside them."
cmp -s "$file.bak" "$file" && fail "The new amount is in the file. But it is in texts.txt.bak as well, so the original is lost. Did sed run twice? Press Reset and run it once."
fail "The new amount is in the file. But texts.txt.bak isn't the same as the original. Press Reset and try again."
