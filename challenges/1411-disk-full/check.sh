# shellcheck shell=bash
. /usr/local/lib/learnbash/check-lib.sh
cd /srv/shop || fail "/srv/shop is gone. Press Reset to get it back."

# Everything that is needed, as the bookkeeping program sees it: under the old path.
lost=$(sha256sum -c /run/learnbash/needed.sha256 2> /dev/null | grep -m 1 -v ': OK$')
if [ -n "$lost" ]; then
  lost=${lost%: FAILED*} folder=${lost%/*}
  if [ -L "$folder" ] && [ ! -e "$folder" ]; then
    fail "/srv/shop/$folder is a link now, but it leads nowhere: $(readlink "$folder"). The path is followed from the folder the link is in."
  fi
  [ ! -L "$folder" ] || fail "/srv/shop/$folder is a link to $(readlink "$folder"), but ${lost##*/} isn't there."
  # Where is it now? (Scans of different years can have the same name, so compare the contents.)
  sum=$(grep -F "  $lost" /run/learnbash/needed.sha256)
  moved=$(find /srv/archive /home/learner -name "${lost##*/}" -exec sha256sum {} + 2> /dev/null | grep -m 1 "^${sum%% *}")
  moved=${moved#*  }
  if [ ! -e "$folder" ]; then
    packed=$(find /srv /home/learner -name '*.tar' -o -name '*.tar.*' -o -name '*.tgz' | head -n 1)
    [ -z "$packed" ] || fail "The files are packed into $packed now. The bookkeeping program needs the files themselves, in /srv/shop/$folder."
    [ -z "$moved" ] || fail "The files are in ${moved%/*} now. But the bookkeeping program looks for them in /srv/shop/$folder, and there is nothing at that path any more."
    fail "/srv/shop/$folder is gone, and everything in it is still needed. Press Reset to get it back."
  fi
  [ ! -e "$lost.gz" ] || fail "/srv/shop/$lost is compressed now, with another name. The bookkeeping program looks for the old one."
  [ -e "$lost" ] || [ -z "$moved" ] ||
    fail "The files are in ${moved%/*} now, but /srv/shop/$folder is still a folder of its own, without them. Something that leads to the files has to take its place."
  fail "/srv/shop/$lost is missing or has changed, and it is still needed. Press Reset to get it back."
fi

[ "$(stat -L -c %d scans/2026)" = "$(stat -c %d .)" ] ||
  fail "scans/2026 is on another disk now. The scanner writes into it, so it should stay on /srv/shop."

free=$(($(df -k --output=avail . | tail -n 1)))
if ((free < 600)); then
  [ -d /srv/archive/scans/2025 ] && [ ! -L scans/2025 ] &&
    fail "The scans of 2025 are on both disks now. The ones on /srv/shop still take as much room as before."
  ((free)) || fail "/srv/shop is still completely full."
  [ -e thumbnails ] || fail "Without the thumbnails, $free KB of /srv/shop are free. That is a beginning, but it should be 600."
  fail "$free KB of /srv/shop are free. It should be 600 at least."
fi
pass "$free KB free, and every scan is where the bookkeeping looks for it. Rohan can go on with his pile of paper."
