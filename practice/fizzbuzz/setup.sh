# shellcheck shell=bash
. /usr/local/lib/learnbash/setup-lib.sh
cd "$LEARNER_HOME" || exit 1
cat > fizzbuzz.sh <<'EOF'
#!/bin/bash
# Usage: ./fizzbuzz.sh NUMBER
EOF
chmod 755 fizzbuzz.sh
fix_owner
