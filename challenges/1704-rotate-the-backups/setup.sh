# shellcheck shell=bash
. /usr/local/lib/learnbash/setup-lib.sh
cd "$LEARNER_HOME" || exit 1
mkdir -p pictures/products pictures/team backups
echo "A white mug on a wooden table" > pictures/products/mug.txt
echo "A teapot, seen from above" > "pictures/products/tea pot.txt"
echo "Everybody in front of the shop" > pictures/team/summer.txt
echo "sort=date" > pictures/.album

# Six older backups and two archives that look like some. All were copied from
# another disk on the same day, so their times say nothing about their age.
cd backups || exit 1
tar -czf pictures-2026-11-02.tar.gz --mtime='2026-11-02 18:00' --owner=learner --group=learner -C .. pictures
tee pictures-2026-10-{05,19}.tar.gz pictures-2026-09-{07,21}.tar.gz pictures-2026-08-24.tar.gz \
  pictures-from-rosa.tar.gz pictures-old-2025-03-17.tar.gz < pictures-2026-11-02.tar.gz > /dev/null
touch -d "2026-11-05 09:12" ./*
fix_owner
