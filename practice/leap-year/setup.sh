# shellcheck shell=bash
. /usr/local/lib/learnbash/setup-lib.sh
cd "$LEARNER_HOME" || exit 1
cat > leap-year.sh <<'EOF'
#!/bin/bash
# Usage: ./leap-year.sh YEAR
# Exit status: 0 for a leap year, 1 for any other year, 2 if YEAR isn't a year
EOF
chmod 755 leap-year.sh
fix_owner
