# shellcheck shell=bash
. /usr/local/lib/learnbash/setup-lib.sh
cd "$LEARNER_HOME" || exit 1
cat > dial.sh <<'EOF'
#!/bin/bash
# Prints the code to dial for a country: dial.sh COUNTRY
codes[Norway]=47
codes[Kenya]=254
codes[Japan]=81
codes[Peru]=51

echo "+${codes[$1]}"
EOF
chmod 755 dial.sh
fix_owner
