# shellcheck shell=bash
. /usr/local/lib/learnbash/check-lib.sh
cd "$LEARNER_HOME" || exit 1
new=.labels.conf
if [ ! -e old-home/$new ] && [ -e $new ]; then
  fail "The settings file is in your home folder now, but it is gone from ~/old-home. Copy it instead of moving it."
fi
[ -z "$(diff -r old-home "$EXPECTED/old-home" 2>&1)" ] || fail "~/old-home has changed. Press Reset to get it back, and only copy from it."
unchanged .bashrc .bash_profile || fail "Your new ~/.bashrc has been replaced. Press Reset, and copy only the one file."

# Anything else that came along.
for name in labels.conf .labels-cache notes.txt invoices .bash_history .nanorc; do
  [ -e "$name" ] || continue
  [ -z "$(diff -r "$name" "old-home/$name" 2>&1)" ] || continue
  [ "$name" = labels.conf ] && fail "~/labels.conf is a copy of the visible file. The settings are in a hidden one."
  fail "~/$name was copied too. Only the hidden settings file should be in your new home folder."
done
if [ ! -e $new ]; then
  copy=$(find . -path ./old-home -prune -o -type f -exec cmp -s {} old-home/$new \; -print | head -n 1)
  [ -z "$copy" ] || fail "The contents have arrived, but as ~/${copy#./}. The file should be directly in ~, with the same name as before."
  fail "The hidden settings file isn't in your home folder yet."
fi
[ -f $new ] || fail "~/$new should be a file."
[ ! $new -ef old-home/$new ] || fail "~/$new is a link to the file in ~/old-home, not a copy of it."
cmp -s $new old-home/$new || fail "~/$new doesn't have the same contents as the one in ~/old-home."
pass "~/$new has moved in, and your own .bashrc is still there."
