# shellcheck shell=bash
. /usr/local/lib/learnbash/setup-lib.sh
cd "$LEARNER_HOME" || exit 1
# 260 lines. Every line with text has its own time, so the checker can tell which line is which.
awk 'BEGIN {
  srand(5)
  kinds = split("INFO  request answered|INFO  cache refreshed|INFO  user logged in|WARN  slow answer from the database|INFO  image resized|INFO  mail sent", kind, "|")
  time = 7 * 3600
  for (n = 1; n <= 260; n++) {
    time += 3 + int(rand() * 40)
    stamp = sprintf("%02d:%02d:%02d ", int(time / 3600), int(time / 60) % 60, time % 60)
    if (n % 9 == 0) print ""
    else if (n == 122) print stamp "WARN  slow answer from the database"
    else if (n == 124 || n == 127 || n == 128) print stamp "ERROR no connection to the database"
    else if (n == 131) print stamp "ERROR checkout stopped"
    else if (n == 139) print stamp "INFO  connected to the database again"
    else print stamp kind[1 + int(rand() * kinds)]
  }
}' > server.log
keep server.log
sed -n '120,140p' server.log > "$EXPECTED/excerpt.txt"
fix_owner
