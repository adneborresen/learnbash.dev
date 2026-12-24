# shellcheck shell=bash
. /usr/local/lib/learnbash/setup-lib.sh
cd "$LEARNER_HOME" || exit 1
# 160 orders: 17 for PA-1.5, and 32 more (23 + 9) that the pattern PA-1.5 also matches.
awk 'BEGIN {
  for (i = 1; i <= 160; i++) {
    n = (i * 37) % 160
    if (n < 17) model = "PA-1.5"
    else if (n < 40) model = "PA-125"
    else if (n < 49) model = "PA-165"
    else if (n < 80) model = "PA-2.5"
    else if (n < 115) model = "PA-30"
    else if (n < 140) model = "PA-1.0"
    else model = "PA-120"
    printf "%d;%s;%d\n", 30200 + i, model, i % 9 ? 1 : 2
  }
}' > adapters.txt
fix_owner
