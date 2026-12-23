# shellcheck shell=bash
. /usr/local/lib/learnbash/setup-lib.sh
cd "$LEARNER_HOME" || exit 1
cat > palindrome.sh <<'EOF'
#!/bin/bash
# Usage: ./palindrome.sh TEXT
# Exit status: 0 for yes, 1 for no
EOF
chmod 755 palindrome.sh
fix_owner
