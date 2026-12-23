# shellcheck shell=bash
. /usr/local/lib/learnbash/setup-lib.sh
mkdir -p /usr/share/label-print /tmp/label-print.2291 /var/log/door
cat > /usr/bin/label-print <<'EOF'
#!/bin/bash
# Prints the address labels of the next day. Started every evening at 21:30.
settings=/etc/label-print.conf
log=/var/log/label-print.log
echo "label-print: 4 printers in $settings, no labels are waiting. The last line of $log is:"
tail -n 1 "$log"
EOF
chmod 755 /usr/bin/label-print
cat > /etc/label-print.conf <<'EOF'
# label-print: which printer is where
start = 21:30
printer.1 = counter
printer.2 = cellar
printer.3 = loft
printer.4 = office
EOF
cat > /usr/share/label-print/label-print.conf <<'EOF'
# An example. Put your own settings where all settings are.
start = 00:00
printer.1 = first-name
printer.2 = second-name
printer.3 = third-name
printer.4 = fourth-name
EOF
cat > /tmp/label-print.conf <<'EOF'
# just trying something, can go
start = 09:00
printer.1 = test-a
printer.2 = test-b
printer.3 = test-c
printer.4 = test-d
EOF
echo "page 1 of 1" > /tmp/label-print.2291/page-1.txt
cat > "$LEARNER_HOME/label-print.conf" <<'EOF'
# label-print (from before we moved to the new building)
start = 21:00
printer.1 = counter
printer.2 = loft
printer.3 = garage
printer.4 = kitchen
EOF
# Six evenings. Printer 4 had a bad one too, three days ago.
awk '
  function line(text) { print strftime("%F %T", t) " " text; t += 37 + n }
  BEGIN {
    now = systime()
    t0 = mktime(strftime("%Y %m %d", now) " 21 30 02")
    for (n = 6; n >= 1; n--) {
      t = t0 - n * 86400
      one = 48 + n; two = 52 + n % 4; three = n == 1 ? 61 : 57 - n; four = 26 + n
      line("start, " one + two + three + four " labels")
      line("printer 1: " one " labels")
      if (n % 2) line("printer 2 does not answer, trying again")
      line("printer 2: " two " labels")
      line(n == 1 ? "ERROR printer 3 does not answer, 61 labels not printed" : "printer 3: " three " labels")
      line(n == 3 ? "ERROR printer 4 does not answer, 29 labels not printed" : "printer 4: " four " labels")
      line("end")
    }
  }' > /var/log/label-print.log
printf 'open 07:58\nclosed 18:04\n' > /var/log/door/front.log
echo "no problems" > /var/log/heating.log
chmod 644 /tmp/label-print.conf
chown -R nobody:nobody /tmp/label-print*
fix_owner
