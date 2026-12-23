# shellcheck shell=bash
. /usr/local/lib/learnbash/setup-lib.sh
cd "$LEARNER_HOME" || exit 1
mkdir -p newsletter /opt/shop
awk 'BEGIN {
  n = split("aiko amara anders bao carmen chidi dana divya elif emeka farah felix gita hana hugo ines " \
            "ivan jamila jonas kaito kofi leila lucia luka mariam mateo mei milan nadia noor olga omar " \
            "paulo priya rosa samir sofia tariq thandi zofia", name, " ")
  for (i = 0; i < 5000; i++) printf "%s%d@%s.example\n", name[i * 17 % n + 1], 100 + i * 7 % 5000, i % 3 ? "mail" : "post"
}' > newsletter/subscribers.txt
cp newsletter/subscribers.txt "$EXPECTED/"
printf 'Winter is tea time!\n\nEnamel teapot: now only 2.90\n' > newsletter/letter.txt
cat > /opt/shop/newsletter-send <<'EOF'
#!/bin/bash
# Sends the newsletter to all addresses in ~/newsletter/subscribers.txt, one after the other.
# Asked to stop, it finishes the current mail and writes down where to continue the next time.
cd ~/newsletter || exit 1
echo "newsletter-send is at work" > sending.lock
stop=no next=
trap 'stop=yes' TERM INT HUP
[ ! -s continue-at.txt ] || { read -r next < continue-at.txt; rm continue-at.txt; }
while read -r address; do
  [ -z "$next" ] || [ "$address" = "$next" ] || continue
  next=
  if [ $stop = yes ]; then
    echo "$address" > continue-at.txt
    break
  fi
  sleep 1        # the mail provider takes one mail a second
  echo "sent to $address" >> /var/log/newsletter.log
done < subscribers.txt
rm sending.lock
EOF
cat > /opt/shop/newsletter-form <<'EOF'
#!/bin/bash
# Takes new subscribers from the form on the website.
while read -r address < /run/newsletter-form; do
  echo "$address" >> /var/log/new-subscribers.log
done
EOF
chmod 755 /opt/shop/*
mkfifo -m 644 /run/newsletter-form
: > /var/log/newsletter.log
chown learner /var/log/newsletter.log
fix_owner

# service PID COMMAND...: runs a program of the learner without a terminal, with this process ID.
# ("&" in a script switches INT off for the program; env switches it on again.)
export HOME=$LEARNER_HOME
service() {
  echo $(($1 - 1)) > /proc/sys/kernel/ns_last_pid
  shift
  setsid chroot --userspec=learner:learner --skip-chdir / env --default-signal=INT "$@" < /dev/null > /dev/null 2>&1 &
  echo $! > "$EXPECTED/${1##*/}"
}
service 1312 /opt/shop/newsletter-form
service 1655 /opt/shop/newsletter-send
until [ -f newsletter/sending.lock ]; do sleep 0.1; done
