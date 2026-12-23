# shellcheck shell=bash
. /usr/local/lib/learnbash/setup-lib.sh
cd "$LEARNER_HOME" || exit 1
# Central European Time. (There are no time zone files here, so the rule is written out.)
printf '\nexport TZ=CET-1CEST,M3.5.0,M10.5.0/3\n' >> .bashrc
fix_owner
