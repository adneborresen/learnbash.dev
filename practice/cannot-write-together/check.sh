# shellcheck shell=bash
. /usr/local/lib/learnbash/check-lib.sh
cd /srv/catalogue || fail "There is no /srv/catalogue any more. Press Reset to get it back."
problem=$(diff -rq "$EXPECTED/catalogue" . | grep -m 1 "$EXPECTED")
[ -z "$problem" ] || fail "One of the files in /srv/catalogue is gone or has other contents than before. Press Reset to get it back."
for name in kim noor; do
  id -nG "$name" 2> /dev/null | tr ' ' '\n' | grep -qx catalogue || fail "$name isn't in the group catalogue any more. Press Reset to get it back."
done

# as USER CODE: runs code like USER, in the shared folder.
as() { su -s /bin/bash "$1" -c "umask 002; cd /srv/catalogue && $2" 2> /dev/null; }
clean_up() { rm -rf /srv/catalogue/.try-* /srv/catalogue/pictures/.try-*; }
trap clean_up EXIT

# What is there now.
for name in kim noor; do
  first=$(as "$name" 'find . ! -writable -print -quit')
  [ "$first" != . ] || fail "$name can't put a new file into /srv/catalogue."
  [ -z "$first" ] || fail "$name still can't change /srv/catalogue/${first#./}."
done

# What they make from now on.
for pair in "kim noor" "noor kim"; do
  maker=${pair% *} other=${pair#* }
  as "$maker" "echo new > .try-$maker && echo new > pictures/.try-$maker && mkdir .try-folder-$maker && echo new > .try-folder-$maker/page" ||
    fail "$maker can't create new files in /srv/catalogue."
  as "$other" "echo changed >> .try-$maker" ||
    fail "The files of today are fine. But when $maker creates a new file in /srv/catalogue, $other can't change it."
  as "$other" "echo changed >> pictures/.try-$maker" ||
    fail "It works in /srv/catalogue. But when $maker creates a new file in /srv/catalogue/pictures, $other can't change it."
  as "$other" "echo changed >> .try-folder-$maker/page && echo new > .try-folder-$maker/page2" ||
    fail "When $maker creates a new folder in /srv/catalogue, $other can't work in it."
done
clean_up

# Everybody else.
open=$(su -s /bin/bash nobody -c 'find /srv/catalogue -writable ! -type l -print -quit' 2> /dev/null)
[ -z "$open" ] || fail "Kim and Noor can work together, but now every user of this machine may change $open."
closed=$(su -s /bin/bash nobody -c 'find /srv/catalogue ! -readable -print -quit' 2> /dev/null)
[ -z "$closed" ] || fail "Kim and Noor can work together, but others, such as the web server, can't read $closed any more."
pass "Kim and Noor can both edit everything, tomorrow's files included, and nobody else can."
