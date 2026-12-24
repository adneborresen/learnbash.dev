# shellcheck shell=bash
. /usr/local/lib/learnbash/setup-lib.sh
cd "$LEARNER_HOME" || exit 1
# The card numbers are the well-known test numbers of the card companies.
cat > support.txt <<'EOF'
2026-12-01 09:14 mei: Hello, order 1000482913 was charged twice to 4242 4242 4242 4242.
2026-12-01 09:15 support: Thank you, we are looking into it. Which date is on the statement?
2026-12-01 09:17 mei: 28/11/2026, two times 84.50
2026-12-01 10:02 sam: my card is 5555-5555-5555-4444, valid until 04/29. Why is it refused?
2026-12-01 10:05 support: Please never send the whole number. The last four digits (4444) are enough.
2026-12-01 11:30 ada: Parcel 003404341612345678 has not arrived.
2026-12-01 11:31 ada: I paid with 4111111111111111. My phone: 0047 5550 1234
2026-12-02 08:20 nikos: 6011111111111117 does not work, 4000056655665556 does. Odd?
2026-12-02 08:26 support: The first one has expired.
2026-12-02 13:44 tomasz: Refund please to GB29 NWBK 6016 1331 9268 19, not to the card.
2026-12-02 13:45 support: Refunds go to the card you paid with: 2223 0031 2200 3222.
2026-12-02 13:47 tomasz: 2223 0031 2200 3222 is lost, the new one is 5105-1051-0510-5100!
2026-12-03 15:09 kim: Voucher 7781-2290-4410 for 12% off, is it still valid in 2027?
2026-12-03 15:12 support: Yes, until 2027-01-31.
2026-12-03 16:40 lena: 4012888888881881
EOF
keep support.txt
cat > "$EXPECTED/support-masked.txt" <<'EOF'
2026-12-01 09:14 mei: Hello, order 1000482913 was charged twice to **** **** **** 4242.
2026-12-01 09:15 support: Thank you, we are looking into it. Which date is on the statement?
2026-12-01 09:17 mei: 28/11/2026, two times 84.50
2026-12-01 10:02 sam: my card is ****-****-****-4444, valid until 04/29. Why is it refused?
2026-12-01 10:05 support: Please never send the whole number. The last four digits (4444) are enough.
2026-12-01 11:30 ada: Parcel 003404341612345678 has not arrived.
2026-12-01 11:31 ada: I paid with ************1111. My phone: 0047 5550 1234
2026-12-02 08:20 nikos: ************1117 does not work, ************5556 does. Odd?
2026-12-02 08:26 support: The first one has expired.
2026-12-02 13:44 tomasz: Refund please to GB29 NWBK 6016 1331 9268 19, not to the card.
2026-12-02 13:45 support: Refunds go to the card you paid with: **** **** **** 3222.
2026-12-02 13:47 tomasz: **** **** **** 3222 is lost, the new one is ****-****-****-5100!
2026-12-03 15:09 kim: Voucher 7781-2290-4410 for 12% off, is it still valid in 2027?
2026-12-03 15:12 support: Yes, until 2027-01-31.
2026-12-03 16:40 lena: ************1881
EOF
fix_owner
