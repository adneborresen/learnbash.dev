# shellcheck shell=bash
. /usr/local/lib/learnbash/setup-lib.sh
cd "$LEARNER_HOME" || exit 1
mkdir -p camera/{entrance,stockroom/{night,day},yard} "$EXPECTED"
cd camera || exit 1

# One picture per line: how many days old it is, the folder, the time. The name begins with the date.
awk -v now="$EPOCHSECONDS" '{
  file = $2 "/" strftime("%Y-%m-%d", now - $1 * 86400) "-" $3 ".jpg"
  print "picture " NR > file
  close(file)
  print "touch -d @" now - $1 * 86400 " " file
  print file > ("/run/learnbash/expected/" ($1 > 30 ? "old" : "new"))
}' <<'EOF' | bash
2 entrance 0812
2 entrance 0813
6 entrance 1755
13 entrance 0930
21 entrance 1204
26 entrance 1641
34 entrance 0755
38 entrance 1822
52 entrance 1010
4 stockroom/day 1115
17 stockroom/day 1402
41 stockroom/day 0948
47 stockroom/day 1330
9 stockroom/night 0204
35 stockroom/night 2351
63 stockroom/night 0317
11 yard 0640
27 yard 1519
33 yard 1207
44 yard 0702
58 yard 2045
EOF
printf 'Pictures may be kept for 30 days at most.\nThese notes and the settings stay.\n' > README.txt
printf 'name = entrance\nangle = 40\n' > entrance/camera.conf
printf 'name = yard\nangle = 75\n' > yard/camera.conf
printf 'Lens cleaned. Everything works.\n' > yard/service-report.txt
touch -d '200 days ago' README.txt entrance/camera.conf yard/camera.conf
touch -d '75 days ago' yard/service-report.txt
fix_owner
