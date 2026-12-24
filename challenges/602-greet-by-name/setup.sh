# shellcheck shell=bash
. /usr/local/lib/learnbash/setup-lib.sh
cd "$LEARNER_HOME" || exit 1
cat > welcome.sh <<'EOF'
#!/bin/bash
echo "Welcome, Sam! Your order ships to Bergen."
EOF
chmod 755 welcome.sh
fix_owner
