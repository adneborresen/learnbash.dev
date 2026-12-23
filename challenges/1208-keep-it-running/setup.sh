# shellcheck shell=bash
. /usr/local/lib/learnbash/setup-lib.sh
cd "$LEARNER_HOME" || exit 1
cat > upload-photos.sh <<'EOF'
#!/bin/bash
# Takes the photos of the shop to the new server, one after the other.
echo "Uploading 1400 photos."
for ((number = 1; number <= 1400; number++)); do
  sleep 5        # a photo takes its time
  echo "Photo $number of 1400 has arrived."
done
EOF
chmod 755 upload-photos.sh
cat > /usr/local/bin/close-terminal <<'EOF'
#!/bin/bash
# What happens when a window is closed or a connection breaks: the shell receives the signal HUP,
# passes it on to all its jobs, and ends.
kill -HUP "$(pgrep -o -t ttyS0 -x bash)"
EOF
chmod 755 /usr/local/bin/close-terminal
# Printed when the next terminal opens.
echo "This is a new terminal." > /etc/motd
keep upload-photos.sh
fix_owner
