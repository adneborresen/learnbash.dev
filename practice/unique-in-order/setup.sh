# shellcheck shell=bash
. /usr/local/lib/learnbash/setup-lib.sh
cd "$LEARNER_HOME" || exit 1
# 90 parcels in a random order. Many are scanned again, directly afterwards or much later. The first
# one is scanned once more at the end.
awk 'BEGIN {
  srand(33)
  for (i = 0; i < 90; i++) parcel[i] = 1000 + 7 * i
  for (i = 89; i > 0; i--) { j = int(rand() * (i + 1)); t = parcel[i]; parcel[i] = parcel[j]; parcel[j] = t }
  for (i = 0; i < 90; i++) {
    print "P-" parcel[i]
    if (rand() < 0.3) print "P-" parcel[i]
    if (i > 5 && rand() < 0.5) print "P-" parcel[int(rand() * i)]
  }
  print "P-" parcel[0]
}' > scans.txt
keep scans.txt
awk '!seen[$0]++' scans.txt > "$EXPECTED/parcels.txt"
fix_owner
