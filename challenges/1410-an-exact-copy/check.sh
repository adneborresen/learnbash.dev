# shellcheck shell=bash
. /usr/local/lib/learnbash/check-lib.sh
cd "$LEARNER_HOME" || exit 1
diff -rq "$EXPECTED/help-pages" help-pages > /dev/null 2>&1 ||
  fail "~/help-pages, the original, has changed or is gone. The first folder is the one to copy from, the second the one to copy to. Press Reset to get it back."
unchanged website/index.html website/about.html ||
  fail "The other pages in ~/website are gone or changed. Only ~/website/help should become a copy of the help pages. Press Reset to get them back."

copy=website/help
[ ! -L "$copy" ] ||
  fail "~/$copy is a link now, not a copy: every half-finished sentence in the original would be on the website at once. It should be a folder of its own."
[ -d "$copy" ] || fail "There is no folder ~/$copy any more. That's where the copy should be."
[ ! -e "$copy/help-pages" ] ||
  fail "The pages are one folder too deep, in ~/$copy/help-pages. A slash at the end of the first folder means \"what is in it\"."

# Lines from diff: "Only in FOLDER: NAME" and "Files A and B differ".
old="" missing="" changed=""
while read -r line; do
  name=${line#*: }
  case $line in
    "Only in $copy"*) old=${old:-$name} ;;
    "Only in"*) missing=${missing:-$name} ;;
    *) name=${line% differ} changed=${changed:-${name##* and "$copy/"}} ;;
  esac
done < <(diff -rq "$EXPECTED/help-pages" "$copy")
if [ -n "$missing" ]; then
  fail "Something from ~/help-pages is missing in ~/$copy: $missing"
elif [ "$changed" = .page-settings ]; then
  fail "The hidden file .page-settings in ~/$copy is still the old one. The shell's * leaves out names that begin with a dot."
elif [ -n "$changed" ]; then
  fail "~/$copy/$changed still has the old contents."
elif [ -n "$old" ]; then
  fail "Everything new is there. But ~/$copy still has something that isn't in ~/help-pages any more: $old"
fi

dates() { (cd "$1" && find . -type f -printf '%TY-%Tm-%Td %TH:%TM %P\n' | sort); }
wrong=$(comm -13 <(dates "$EXPECTED/help-pages") <(dates "$copy") | head -n 1)
[ -z "$wrong" ] || fail "The contents are right, but the dates aren't: ${wrong#* * } has got a new one. Next time, every file would look changed."
pass "The website has the help pages of today, all of them and nothing else."
