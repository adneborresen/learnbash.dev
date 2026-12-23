# shellcheck shell=bash
. /usr/local/lib/learnbash/setup-lib.sh
cd "$LEARNER_HOME" || exit 1
printf 'amara@example.com\ntomasz@example.com\npriya@example.com\n' > customers.txt
printf 'office@example.com\n' > test-group.txt
cat > send-newsletter.sh <<'EOF'
#!/bin/bash
# On a practice machine, nothing leaves the house.
echo "No mail server on this machine: nothing was sent."
EOF
chmod 755 send-newsletter.sh
# Everyday work, with the newsletters in between.
awk 'BEGIN {
  n = split("ls|cd ~/shop|ls -l|cat notes.txt|cat orders.txt|grep open orders.txt|cd ~|nano notes.txt|" \
    "sort -nr visit-counts.txt|grep ERROR logs/app.log|cat rota.txt|cd ~/lists|ls *.txt|grep -v INFO logs/app.log|" \
    "wc -l orders.txt|cp orders.txt backup/orders.txt|cd ..|cut -d , -f 2 products.csv|less memo.txt|./make-label.sh", daily, "|")
  for (i = 1; i <= 156; i++) {
    if (i == 23) print "./send-newsletter.sh --list customers.txt --subject \"Spring sale 2026\" --pause 30"
    else if (i == 67) print "./send-newsletter.sh --list test-group.txt --subject \"Winter sale\" --pause 1"
    else if (i == 69) print "./send-newsletter.sh --list customers.txt --subject \"Winter sale\" --pause 20"
    else if (i == 101) print "nano spring-sale-2027.txt"
    else if (i == 104) print "./send-newsletter.sh --list test-group.txt --subject \"Spring sale 2027\" --pause 1"
    else if (i == 107) print "./send-newsletter.sh --list customers.txt --subject \"Spring sale 2027\" --pause 45"
    else if (i == 121) print "grep \"Spring sale 2027\" replies.txt | wc -l"
    else if (i == 139) print "./send-newsletter.sh --list test-group.txt --subject \"New opening hours\" --pause 5"
    else print daily[(i * 7 + int(i / 9)) % n + 1]
  }
}' > .bash_history
chmod 600 .bash_history
fix_owner
