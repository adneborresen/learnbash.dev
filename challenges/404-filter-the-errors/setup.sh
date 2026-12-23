# shellcheck shell=bash
. /usr/local/lib/learnbash/setup-lib.sh
cd "$LEARNER_HOME" || exit 1
mkdir -p newsletter
# 120 subscribers at three mail providers; what happens to each is fixed. At post.example
# 36 messages: 20 sent, 16 refused. Another 8 are refused elsewhere.
awk 'BEGIN {
  n = split("aiko amara anders bao carmen chidi dana divya elif emeka farah felix gita hana hugo ines " \
            "ivan jamila jonas kaito kofi leila lucia luka mariam mateo mei milan nadia noor olga omar " \
            "paulo priya rosa samir sofia tariq thandi zofia", name, " ")
  srand(404)
  for (i = 0; i < 120; i++) {
    where = (i * 7 % 10 < 3) ? "post.example" : (i % 2 ? "webmail.example" : "letterbox.example")
    if (where == "post.example") state = (i % 12 < 5) ? "full" : "ok"
    else state = (i % 11 == 4) ? "unknown" : "ok"
    printf "%s.%d@%s %s\n", name[i % n + 1], 10 + i, where, state
  }
}' > newsletter/subscribers.txt

cat > newsletter.sh <<'EOF'
#!/bin/bash
# Sends the newsletter to every subscriber. This is a rehearsal: no mail leaves the machine.
while read -r address state; do
  case $state in
    ok) echo "sent to $address" ;;
    full) echo "refused by $address: mailbox full" >&2 ;;
    *) echo "refused by $address: no such mailbox" >&2 ;;
  esac
done < ~/newsletter/subscribers.txt
EOF
chmod 755 newsletter.sh
fix_owner
