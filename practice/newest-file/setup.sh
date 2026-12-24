# shellcheck shell=bash
. /usr/local/lib/learnbash/setup-lib.sh
cd "$LEARNER_HOME" || exit 1
mkdir shared
# The time of the last change, and the name. Two files have the same minute (26 November, 17:42),
# and the files with the latest dates in their names aren't the newest. (patch creates all the files
# with these times at once, which is much faster than running touch for each.)
awk '{
  time = $1 " " $2
  name = substr($0, 21)
  printf "--- /dev/null\n+++ shared/%s\t%s +0000\n@@ -0,0 +1,2 @@\n+File: %s\n+Saved by the office.\n", name, time, name
}' <<'EOF' | patch -s -Z -p0
2026-03-02 09:14:20 address-list.txt
2026-11-20 08:55:31 advent-calendar-2026-12.txt
2025-11-28 16:20:07 black-friday-2025.txt
2026-11-24 11:02:44 black-friday-2026.txt
2026-08-11 10:31:05 bank-details.txt
2026-06-30 15:48:12 budget-2027.txt
2026-10-05 13:27:50 cleaning-rota.txt
2026-04-17 09:03:33 colours.txt
2026-11-26 17:42:51 delivery terms.txt
2026-09-22 14:11:09 delivery times.txt
2026-11-25 18:30:02 door-code.txt
2026-07-08 08:47:26 emergency-contacts.txt
2026-02-13 12:00:41 fire-drill.txt
2026-05-19 16:35:18 gift-wrapping.txt
2026-10-29 10:20:55 holiday-plan-2027.txt
2026-09-03 09:41:37 insurance.txt
2026-11-12 17:08:14 inventory hall A.txt
2026-11-26 17:42:08 inventory hall B.txt
2026-11-12 17:15:49 inventory hall C.txt
2025-12-19 11:29:03 inventory-2025-12-31.txt
2026-01-26 13:52:22 key-list.txt
2026-08-27 15:04:58 label-sizes.txt
2026-06-04 10:10:10 lost-and-found.txt
2026-11-19 09:36:45 meeting-2026-11-19.txt
2026-11-26 09:05:12 meeting-2026-11-26.txt
2026-11-26 14:58:39 newsletter-december.txt
2026-10-30 16:44:01 newsletter-november.txt
2026-07-21 11:18:27 opening-hours.txt
2026-03-25 14:26:53 packing-guide.txt
2026-10-14 12:39:16 price-list-2027.txt
2026-05-06 08:21:34 printer-help.txt
2026-09-15 17:33:40 returns.txt
2026-11-03 10:57:28 shelf-plan.txt
2026-04-02 15:13:06 shop-rules.txt
2026-11-26 16:20:33 staff-party.txt
2026-08-19 09:59:47 suppliers.txt
2026-11-02 07:45:29 tea-order.txt
2026-10-21 13:06:11 training.txt
2026-11-17 11:50:25 voucher-codes.txt
2026-01-09 14:32:59 wifi.txt
EOF
fix_owner
