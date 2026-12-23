# shellcheck shell=bash
. /usr/local/lib/learnbash/check-lib.sh
file=$LEARNER_HOME/packers.txt
unchanged packed.txt || fail "~/packed.txt has changed. Press Reset to get it back, and save the names as ~/packers.txt."
[ -e "$file" ] || fail "There is no ~/packers.txt yet."
[ -f "$file" ] || fail "~/packers.txt should be a file."
[ -s "$file" ] || fail "~/packers.txt is empty. Was there an error message in the terminal?"

# The first line that is wrong. Spaces around a name do no harm.
problem=$(awk '
  function trimmed(text) { gsub(/^[ \t]+|[ \t]+$/, "", text); return text }
  FILENAME == ARGV[1] { name[FNR] = $0; next }
  FILENAME == ARGV[2] { line[FNR] = $0; lines = FNR; next }
  { mine = FNR }
  FNR <= lines && !found && trimmed($0) != name[FNR] { found = FNR; got = $0 }
  END {
    if (mine != lines && mine + 0 != 0) print "~/packers.txt has " mine " lines. ~/packed.txt has " lines ", and every one of them needs its name."
    else if (found) printf "Line %d of ~/packers.txt is %s. The same line of ~/packed.txt is: \"%s\"\n", found, got == "" ? "empty" : "\"" got "\"", line[found]
  }' "$EXPECTED/packers.txt" "$EXPECTED/packed.txt" "$file")
[ -z "$problem" ] || fail "$problem"
pass "30 parcels, 30 names, in the same order."
