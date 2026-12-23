# shellcheck shell=bash
. /usr/local/lib/learnbash/setup-lib.sh
cd "$LEARNER_HOME" || exit 1
cat > password-check.sh <<'EOF'
#!/bin/bash
# Usage: echo PASSWORD | ./password-check.sh
EOF
chmod 755 password-check.sh
fix_owner
