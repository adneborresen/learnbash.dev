# shellcheck shell=bash
. /usr/local/lib/learnbash/setup-lib.sh
allow_sudo
addgroup catalogue
for name in kim noor; do
  adduser -D "$name" 2> /dev/null
  addgroup "$name" catalogue
  # What they create is writable for the group of the file.
  echo 'umask 002' > "/home/$name/.profile"
done
cd /srv || exit 1
mkdir -p catalogue/pictures
cd catalogue || exit 1
printf 'Blue mug\nStoneware, 300 ml.\n' > mugs.txt
printf 'Tea towels\nLinen, set of two.\n' > towels.txt
printf 'Desk lamp\nBrass, with a green shade.\n' > "desk lamp.txt"
printf 'picture of the blue mug\n' > pictures/mug.jpg
printf 'picture of the desk lamp\n' > "pictures/desk lamp.jpg"
mkdir -p "$EXPECTED"
cp -a /srv/catalogue "$EXPECTED/catalogue"
chown -R kim:kim .
chown noor:noor "desk lamp.txt" "pictures/desk lamp.jpg"
chmod 664 -- *.txt pictures/*
