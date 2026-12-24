# shellcheck shell=bash
. /usr/local/lib/learnbash/setup-lib.sh
cd "$LEARNER_HOME" || exit 1
printf 'LMP0452BLK\nTEA7031OAK\nLMP045\nRUG0088RED\n' > scanned.txt
fix_owner
