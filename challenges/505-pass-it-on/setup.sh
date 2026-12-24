# shellcheck shell=bash
. /usr/local/lib/learnbash/setup-lib.sh
cd "$LEARNER_HOME" || exit 1
cat > make-label.sh <<'EOF'
#!/bin/bash
# Writes the sender's label for a parcel. Used by all branches.
if [ -z "$BRANCH" ]; then
  echo "make-label: the variable BRANCH is not set, no label written" >&2
  exit 1
fi
{
  echo "From: branch $BRANCH"
  echo "Return address: Harbour Mugs, branch $BRANCH, returns desk"
  echo "Label made by make-label 2.3"
} > "$HOME/label.txt"
echo "Label for branch $BRANCH written to ~/label.txt"
EOF
chmod 755 make-label.sh
keep make-label.sh
fix_owner
