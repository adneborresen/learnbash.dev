# shellcheck shell=bash
. /usr/local/lib/learnbash/setup-lib.sh
cd "$LEARNER_HOME" || exit 1
mkdir -p camera/{entrance,stockroom/{night,day},yard} "$EXPECTED"
cd camera || exit 1

# One picture per line: how many days old it is, the folder, the time. The name begins with the date.
awk -v now="$EPOCHSECONDS" '{
  file = $2 "/" strftime("%Y-%m-%d", now - $1 * 86400) "-" $3 ".jpg"
  print "picture " NR > file
  print file > ("/run/learnbash/expected/" ($1 > 30 ? "old" : "new"))
  same_day[$1] = same_day[$1] " " file
}
END { for (days in same_day) print "touch -d @" now - days * 86400 same_day[days] }' <<'EOF' | bash
2 entrance 0812
2 entrance 0813
2 stockroom/day 1115
6 entrance 1755
6 stockroom/night 0204
12 entrance 0930
12 yard 0640
19 entrance 1204
19 stockroom/day 1402
27 entrance 1641
27 yard 1519
34 entrance 0755
34 stockroom/night 2351
34 yard 1207
38 entrance 1822
46 stockroom/day 0948
46 stockroom/day 1330
46 yard 0702
55 entrance 1010
55 yard 2045
63 stockroom/night 0317
EOF
printf 'Pictures may be kept for 30 days at most.\nThese notes and the settings stay.\n' > README.txt
printf 'name = entrance\nangle = 40\n' > entrance/camera.conf
printf 'name = yard\nangle = 75\n' > yard/camera.conf
printf 'Lens cleaned. Everything works.\n' > yard/service-report.txt
touch -d '200 days ago' README.txt entrance/camera.conf yard/camera.conf
touch -d '75 days ago' yard/service-report.txt
fix_owner
