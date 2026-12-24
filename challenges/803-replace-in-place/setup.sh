# shellcheck shell=bash
. /usr/local/lib/learnbash/setup-lib.sh
cd "$LEARNER_HOME" || exit 1
cat > link.sh <<'EOF'
#!/bin/bash
# Prints the web address of a photo, for the newsletter.
echo "Photo: $1"
echo "Link: https://shop.example/photos/$1"
EOF
chmod 755 link.sh
fix_owner
