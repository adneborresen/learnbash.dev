# shellcheck shell=bash
. /usr/local/lib/learnbash/setup-lib.sh
cd "$LEARNER_HOME" || exit 1
cat > notice.txt <<'EOF'
Free gift wrapping until 24 December.
Orders after 14:00 leave the next day.
EOF
cat > change-notice.sh <<'EOF'
#!/bin/bash
# Changes the notice at the top of the website, and says which version is online.
version() {   # a number calculated from the text: another text, another number
  local sum
  sum=$(cksum < ~/notice.txt)
  echo "$((${sum%% *} % 9000 + 1000))"
}
before=$(version)
vi ~/notice.txt
after=$(version)
if [ "$before" = "$after" ]; then
  echo "Nothing has changed. Version $after is still online."
else
  echo "The notice has changed. Version $after is online now."
fi
EOF
chmod 755 change-notice.sh
keep notice.txt
fix_owner
