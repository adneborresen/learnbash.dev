# shellcheck shell=bash
. /usr/local/lib/learnbash/setup-lib.sh
cd "$LEARNER_HOME" || exit 1
echo lantern > todays-word.txt
cat > courier.sh <<'EOF'
#!/bin/bash
word=$(cat ~/todays-word.txt)
echo "Correct. Hand over the parcels."
EOF
chmod 755 courier.sh
fix_owner
