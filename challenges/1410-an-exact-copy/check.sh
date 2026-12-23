# shellcheck shell=bash
. /usr/local/lib/learnbash/check-lib.sh
cd "$LEARNER_HOME" || exit 1
diff -rq "$EXPECTED/help-pages" help-pages > /dev/null 2>&1 ||
  fail "~/help-pages, the original, has changed. The first folder is the one to copy from, the second the one to copy to. Press Reset to get it back."
unchanged website/index.html website/impressum.html ||
  fail "The other pages in ~/website are gone or changed. Only ~/website/help should become a copy of the help pages. Press Reset to get them back."

copy=website/help
[ -d "$copy" ] || fail "There is no folder ~/$copy any more. That's where the copy should be."
[ ! -e "$copy/help-pages" ] ||
  fail "The pages are one folder too deep, in ~/$copy/help-pages. A slash at the end of the first folder means \"what is in it\"."

old="" missing=""
while read -r line; do
  name=${line#*: }
  case $line in
    "Only in $copy"*) old=$name; break ;;
    "Only in"*) missing=$name ;;
    *) missing=changed ;;
  esac
done < <(diff -rq "$EXPECTED/help-pages" "$copy")
[ "$missing" != changed ] || fail "Some pages in ~/$copy still have the old text."
[ "$missing" != .page-settings ] || fail "The hidden file .page-settings is missing in ~/$copy. The shell's * leaves it out."
[ -z "$missing" ] || fail "Something from ~/help-pages is missing in ~/$copy: $missing"
[ -z "$old" ] || fail "Everything new is there. But ~/$copy still has something that isn't in ~/help-pages any more: $old"

dates() { (cd "$1" && find . -type f -printf '%TY-%Tm-%Td %TH:%TM %P\n' | sort -k 3); }
wrong=$(comm -13 <(dates "$EXPECTED/help-pages" | sort) <(dates "$copy" | sort) | head -n 1)
[ -z "$wrong" ] || fail "The contents are right, but the dates aren't: ${wrong#* * } has got a new one. Next time, every file would look changed."
pass "The website has the help pages of today, all of them and nothing else."
