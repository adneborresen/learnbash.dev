# shellcheck shell=bash
. /usr/local/lib/learnbash/setup-lib.sh
cd "$LEARNER_HOME" || exit 1
awk 'BEGIN {
  print "02:00:00 INFO  night jobs started"
  for (i = 1; i <= 28; i++)
    printf "02:%02d:%02d INFO  database table %d of 28 exported\n", int(i * 27 / 60), i * 27 % 60, i
  print "02:14:07 INFO  all tables exported"
  print "02:14:08 INFO  free space on the backup disk: 212 MB"
  print "02:14:09 INFO  tonight\047s backup needs 380 MB"
  print "02:14:09 ERROR backup stopped"
  print "02:14:10 INFO  mail sent to the office"
  print "02:14:11 INFO  cleaning up"
  print "02:14:12 INFO  night jobs finished"
}' > night.log
fix_owner
