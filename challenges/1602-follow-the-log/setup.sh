# shellcheck shell=bash
. /usr/local/lib/learnbash/setup-lib.sh
log=/var/log/scanners.log
# The last forty minutes. The battery of gate 4 was changed three minutes ago.
awk '
  BEGIN {
    srand(1602)
    parcel = 48200
    end = systime()
    for (t = end - 2400; t < end; t += 2 + int(rand() * 9)) {
      stamp = strftime("%F %T", t)
      gate = 1 + int(rand() * 6)
      if (gate != 4) {
        parcel++
        if (rand() < 0.03) print stamp " gate " gate " ERROR E08 no label on the parcel"
        else print stamp " gate " gate " ok parcel " parcel
      }
      else if (t < end - 1500) print stamp " gate 4 ok parcel " ++parcel
      else if (t < end - 230) print stamp " gate 4 ERROR E31 battery low"
      else if (!off) { print stamp " gate 4 switched off"; off = 1 }
      else if (t > end - 100 && !on) { print stamp " gate 4 switched on, battery 100%"; on = 1 }
    }
    if (!on) print strftime("%F %T", end) " gate 4 switched on, battery 100%"
  }' > "$log"

# The scanners at work: two or three lines a second, and one of gate 4 every eight seconds or so. A tail
# that ends at once shows it only now and then.
cat > /usr/local/bin/scanners <<'EOF'
#!/bin/bash
# Writes a line to the log for every parcel that goes through a gate.
log=/var/log/scanners.log
parcel=48600
gates=(2 5 1 6 3 1 2 6 5 3 2 1 6)
pauses=(0.5 0.3 0.6 0.4 0.2)
write() { printf '%(%F %T)T gate %s\n' -1 "$1" >> "$log"; }
for ((i = 1; ; i++)); do
  read -r -t "${pauses[i % 5]}" <> /run/quiet    # nobody writes into this pipe: it is a pause
  if ((i % 20 == 12)); then
    write "4 ERROR E17 no light from the laser"
  elif ((i % 47 == 0)); then
    write "5 ERROR E08 no label on the parcel"
  else
    write "${gates[i % 13]} ok parcel $((++parcel))"
  fi
done
EOF
chmod 755 /usr/local/bin/scanners
mkfifo /run/quiet
setsid /usr/local/bin/scanners < /dev/null > /dev/null 2>&1 &
fix_owner
