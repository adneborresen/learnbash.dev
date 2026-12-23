# shellcheck shell=bash
. /usr/local/lib/learnbash/setup-lib.sh
cd "$LEARNER_HOME" || exit 1
printf 'teresa:x:1001:1001:Teresa Lindqvist:/home/teresa:/bin/bash\ndmitri:x:1002:1002:Dmitri Volkov:/home/dmitri:/bin/bash\n' >> /etc/passwd
printf 'teresa:x:1001:\ndmitri:x:1002:\naccounts:x:1100:teresa,dmitri\n' >> /etc/group
mkdir wages
awk 'BEGIN {
  n = split("Abena Bruno Farah Joaquin Keiko Marit Tendai", name, " ")
  srand(1301)
  for (month = 1; month <= 8; month++) {
    file = sprintf("wages/2026-%02d.csv", month)
    print "name,hours,paid" > file
    for (i = 1; i <= n; i++) {
      hours = 60 + int(rand() * 100)
      printf "%s,%d,%d\n", name[i], hours, hours * (16 + i % 4) > file
    }
    close(file)
  }
}'
cat > wages/total.sh <<'EOF'
#!/bin/bash
# Adds up what was paid, in all lists together.
awk -F , 'FNR > 1 { total += $3 } END { print "Paid so far: " total " EUR" }' /home/learner/wages/*.csv
EOF
mkdir -p "$EXPECTED"
cat wages/* > "$EXPECTED/wages"
fix_owner
chown learner:accounts wages/*
chmod 664 wages/2026-02.csv
chmod 600 wages/2026-03.csv
chmod 755 wages/2026-04.csv
chmod 640 wages/2026-05.csv
chmod 440 wages/2026-06.csv
chmod 666 wages/2026-07.csv
chmod 604 wages/2026-08.csv
chmod 744 wages/total.sh
