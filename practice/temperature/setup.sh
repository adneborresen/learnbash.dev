# shellcheck shell=bash
. /usr/local/lib/learnbash/setup-lib.sh
cd "$LEARNER_HOME" || exit 1
cat > convert <<'EOF'
#!/bin/bash
# Usage: ./convert TEMPERATURE   (for example 21C or 350F)
EOF
chmod 755 convert
fix_owner
