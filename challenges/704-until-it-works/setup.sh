# shellcheck shell=bash
. /usr/local/lib/learnbash/setup-lib.sh
cd "$LEARNER_HOME" || exit 1
echo 3 > wakes-up-at.txt
cat > call-terminal.sh <<'EOF'
#!/bin/bash
# Calls the card terminal once and waits a second for its answer.
# Exit status: 0 if it answers, 1 if it doesn't.
echo "Calling the terminal ..."
sleep 1

# A pretend terminal: it counts the calls of the script that is running.
count=/tmp/calls-from-$PPID
calls=$(( $(cat $count 2> /dev/null) + 1 ))
if (( calls < $(cat ~/wakes-up-at.txt) )); then
  echo $calls > $count
  exit 1
fi
rm -f $count
EOF
cat > wake-terminal.sh <<'EOF'
#!/bin/bash
~/call-terminal.sh
echo "Answered at call 1."
EOF
chmod 755 call-terminal.sh wake-terminal.sh
keep call-terminal.sh
fix_owner
