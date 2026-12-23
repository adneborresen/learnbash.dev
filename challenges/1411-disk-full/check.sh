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
  if [ ! -e "$folder" ]; then
    [ -n "$(find /srv/archive -name "${lost##*/}" -path "*${folder##*/}*" 2> /dev/null)" ] &&
      fail "The files are on the other disk now. But the bookkeeping program looks for them in /srv/shop/$folder, and there is nothing at that path any more."
    fail "/srv/shop/$folder is gone, and everything in it is still needed. Press Reset to get it back."
  fi
  fail "/srv/shop/$lost is missing or has changed, and it is still needed. Press Reset to get it back."
fi

[ "$(stat -L -c %d scans/2026)" = "$(stat -c %d .)" ] ||
  fail "scans/2026 is on another disk now. The scanner writes into it, so it should stay on /srv/shop."

free=$(($(df -k --output=avail . | tail -n 1)))
if ((free < 1000)); then
  [ -d /srv/archive/scans/2025 ] && [ ! -L scans/2025 ] &&
    fail "Only $free KB of /srv/shop are free. The scans of 2025 are on both disks now."
  [ -e thumbnails ] || fail "$free KB of /srv/shop are free now that the thumbnails are gone. That isn't enough yet: it should be 1 MB."
  fail "Only $free KB of /srv/shop are free. It should be 1 MB at least."
fi
pass "$free KB free, and every scan is where the bookkeeping looks for it. Rohan can go on with his pile of paper."
