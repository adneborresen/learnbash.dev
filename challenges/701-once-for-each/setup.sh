# shellcheck shell=bash
. /usr/local/lib/learnbash/setup-lib.sh
cd "$LEARNER_HOME" || exit 1
mkdir -p branches/{lyon,porto,leeds,cork,turin,"the hague"}
cat > notice.txt <<'EOF'
From Monday, all branches open at 9:30.
Please put the new times on the door.
EOF
cat > post.sh <<'EOF'
#!/bin/bash
cp ~/notice.txt ~/branches/"$1"/
echo "Posted: $1"
EOF
chmod 755 post.sh
keep notice.txt
fix_owner
