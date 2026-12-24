# shellcheck shell=bash
. /usr/local/lib/learnbash/setup-lib.sh
# attach DISK FOLDER SIZE: a small file system in memory, with the name of a real disk.
attach() {
  mkdir -p "$2"
  mount -t tmpfs -o "size=$3,mode=755" "/dev/$1" "$2"
}
attach vdb1 /srv/media 2M
attach vdc1 /srv/media/products 1M
attach vdd1 /srv/backup 1600K

# Zeros instead of films and pictures: only the room they take matters. The pictures belong to the website.
mkdir -p /srv/media/films /srv/media/products/{lamps,scarves,mugs}
head -c 840000 /dev/zero > /srv/media/films/how-we-make-candles.mp4
head -c 840000 /dev/zero > /srv/media/products/lamps/all-lamps.zip
head -c 90000 /dev/zero > /srv/media/products/mugs/mug-red.jpg
head -c 40000 /dev/zero > /srv/media/products/scarves/scarf-blue.jpg
head -c 1620000 /dev/zero > /srv/backup/monday.tar
