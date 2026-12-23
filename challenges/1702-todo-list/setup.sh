# shellcheck shell=bash
. /usr/local/lib/learnbash/setup-lib.sh
cd "$LEARNER_HOME" || exit 1
cat > todo.txt <<'EOF'
Order packing tape
Call the plumber
Move the scans to \\office\archive
Order packing tape
EOF
fix_owner
