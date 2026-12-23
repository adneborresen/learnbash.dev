# shellcheck shell=bash
. /usr/local/lib/learnbash/setup-lib.sh
cd "$LEARNER_HOME" || exit 1
cat > orders.txt <<'EOF'
4401 Moreau    3 mugs           packed
4402 Haddad    1 teapot         waiting
4403 Lindqvist 2 kettles        packed
4404 Okafor    1 tray           waiting
4405 Petrov    6 bowls          packed
4406 Tanaka    1 teapot, 4 cups waiting
4407 Silva     2 mugs           collected
EOF
cat > routine.txt <<'EOF'
echo "Still waiting:"
grep waiting ~/orders.txt | wc -l
echo "First in line:"
grep waiting ~/orders.txt | head -n 1
EOF
keep orders.txt routine.txt
fix_owner
