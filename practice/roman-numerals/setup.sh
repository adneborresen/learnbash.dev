# shellcheck shell=bash
. /usr/local/lib/learnbash/setup-lib.sh
cd "$LEARNER_HOME" || exit 1
cat > roman.sh <<'EOF'
#!/bin/bash
# Usage: ./roman.sh NUMBER   (1 to 3999)
EOF
chmod 755 roman.sh
fix_owner
