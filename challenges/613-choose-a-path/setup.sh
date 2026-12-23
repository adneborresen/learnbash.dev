# shellcheck shell=bash
. /usr/local/lib/learnbash/setup-lib.sh
cd "$LEARNER_HOME" || exit 1
mkdir website
echo clsoe > website/state.txt
cat > shop.sh <<'EOF'
#!/bin/bash
echo "$1" > ~/website/state.txt
echo "The shop is $1."
EOF
chmod 755 shop.sh
fix_owner
