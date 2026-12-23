# shellcheck shell=bash
. /usr/local/lib/learnbash/check-lib.sh
cd "$LEARNER_HOME" || exit 1
diff -rq --no-dereference "$EXPECTED/catalogue" catalogue > /dev/null 2>&1 ||
  fail "~/catalogue itself has changed. Press Reset to get it back; the archive belongs next to it, not in it."

archive=$LEARNER_HOME/catalogue.tar.gz
if [ ! -f "$archive" ]; then
  [ ! -f z ] || fail "tar has called the archive \"z\". The name comes right after the f, so f has to be the last letter: -czf."
  other=$(find . -name '*.tar*' -o -name '*.tgz' -o -name '*.gz' | head -n 1)
  [ -z "$other" ] || fail "There is no ~/catalogue.tar.gz yet, only ~/${other#./}. The print shop needs exactly this name."
  fail "There is no ~/catalogue.tar.gz yet."
fi
[ -s "$archive" ] || fail "~/catalogue.tar.gz is empty."
kb=$(($(stat -c %s "$archive") / 1024 + 1))

# Unpack it as the print shop would, and look at what they get.
new=$(mktemp -d /run/learnbash/unpack.XXXXXX)
if ! tar -xzf "$archive" -C "$new" 2> /dev/null; then
  # An archive that isn't compressed has this word in its first record.
  [ "$(tail -c +258 "$archive" | head -c 5 | tr -d '\0')" != ustar ] ||
    fail "~/catalogue.tar.gz is an archive, but it isn't compressed: it has $kb KB. The name alone doesn't change that."
  tar -tf "$archive" > /dev/null 2>&1 &&
    fail "~/catalogue.tar.gz is compressed, but not with gzip, as its name says. The print shop can't open it. The option for gzip is -z."
  fail "~/catalogue.tar.gz isn't an archive that tar can unpack. Make it again."
fi
cd "$new" || exit 1
shopt -s dotglob nullglob
top=(*)
if [ ! -d catalogue ]; then
  found=$(find . -type d -name catalogue -printf '%P\n' | head -n 1)
  [ -z "$found" ] || fail "In the archive, the folder is called $found. The print shop would get your folders around it. Pack it from the folder that contains it."
  fail "The archive has no folder catalogue in it. The print shop would get loose files and folders${top[0]:+, such as ${top[0]}}."
fi
((${#top[@]} == 1)) || fail "The print shop would get more than the folder catalogue: ${top[*]}. The archive should have only the catalogue in it."

difference=$(diff -rq "$EXPECTED/catalogue" catalogue | head -n 1)
name=${difference##*: }
case $difference in
  "") pass "37 files in one, and $kb KB instead of 350. The print shop can begin." ;;
  *": .print-settings") fail "The hidden file .print-settings isn't in the archive. The shell's * leaves out names that begin with a dot." ;;
  "Only in $EXPECTED"*) fail "The archive is missing something from ~/catalogue: $name" ;;
  "Only in"*) fail "The archive has something in it that isn't part of the catalogue: $name" ;;
esac
fail "A file in the archive has other contents than in ~/catalogue. Make the archive again."
