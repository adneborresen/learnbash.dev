# shellcheck shell=bash
. /usr/local/lib/learnbash/setup-lib.sh
cd "$LEARNER_HOME" || exit 1
# Badge numbers with 1 to 3 digits, right-aligned, and names of 2 to 11 letters, left-aligned:
# the number of spaces before and between the words is different on nearly every line.
awk 'BEGIN {
  n = split("7 Amara,104 Jo,12 Bartholomew,31 Mei,8 Santiago,115 Ulrike,46 Oluwaseun,3 Ilse,72 Dmitri,21 Fatoumata," \
            "9 Bo,64 Marguerite,110 Kenji,17 Aleksandra,5 Rui,53 Nomvula,102 Sven,38 Guadalupe,6 Yan,90 Thandiwe," \
            "27 Eleni,113 Christopher,14 Pim,81 Rosalind,2 Abdi,49 Veronika,108 Tess,66 Emmanuel", who, ",")
  for (i = 1; i <= n; i++) {
    split(who[i], p, " ")
    t = 461 + i * 3 + (i * 7) % 3
    printf "%4d  %-12s %02d:%02d  %s\n", p[1], p[2], int(t / 60), t % 60, (i % 3 ? "front" : "back")
  }
}' > clock.txt
keep clock.txt
awk '{ print $3, $2 }' clock.txt > "$EXPECTED/arrivals.txt"
fix_owner
