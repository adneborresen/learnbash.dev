# shellcheck shell=bash
. /usr/local/lib/learnbash/setup-lib.sh
cd "$LEARNER_HOME" || exit 1
mkdir -p photos/{lund,rossi} /opt/shop "$EXPECTED"
awk 'BEGIN {
  split("lund/lamp-small lund/lamp-large lund/shelf rossi/sofa-red rossi/sofa-blue rossi/armchair rossi/footstool", name, " ")
  for (i in name) printf "picture of %s\n", name[i] > ("photos/" name[i] ".jpg")
}'
printf 'yesterday 16:32 sofa-red.jpg: done\nyesterday 16:33 sofa-blue.jpg: done\nyesterday 16:34 armchair.jpg: reading ...\n' > photos/rossi/resize.log
printf 'today 09:12 lamp-small.jpg: done\ntoday 09:14 lamp-large.jpg: done\ntoday 09:15 shelf.jpg: reading ...\n' > photos/lund/resize.log
cat > /opt/shop/photo-resize <<'EOF'
#!/bin/bash
# Makes small pictures from the large ones of a supplier.
# Usage: photo-resize SUPPLIER
trap '' TERM INT HUP      # nobody may interrupt a picture
cd ~/photos/"$1" || exit 1
if [ -e resize.lock ]; then
  echo "photo-resize: ~/photos/$1/resize.lock exists, so another one is working here." >&2
  exit 1
fi
echo "photo-resize is working in this folder" > resize.lock
# The resizer reports each picture when it is done.
while read -r picture < /run/resizer; do
  echo "$picture: done" >> resize.log
done
rm resize.lock
EOF
chmod 755 /opt/shop/photo-resize
# It never reports anything here, so both copies wait.
mkfifo -m 644 /run/resizer
fix_owner

# service PID NAME COMMAND...: runs a program of the learner without a terminal, with this process ID.
export HOME=$LEARNER_HOME
service() {
  echo $(($1 - 1)) > /proc/sys/kernel/ns_last_pid
  setsid chroot --userspec=learner:learner --skip-chdir / "${@:3}" < /dev/null > /dev/null 2>&1 &
  echo $! > "$EXPECTED/$2"
}
service 1409 rossi /opt/shop/photo-resize rossi
service 1836 lund /opt/shop/photo-resize lund
until [ -s photos/rossi/resize.lock ] && [ -s photos/lund/resize.lock ]; do sleep 0.1; done
