# shellcheck shell=bash
. /usr/local/lib/learnbash/setup-lib.sh
cd "$LEARNER_HOME" || exit 1
mkdir download
cd download || exit 1
# Twelve parts of 4000 characters.
awk 'BEGIN {
  srand(7)
  chars = "ABCDEFGHIJKLMNOPQRSTUVWXYZabcdefghijklmnopqrstuvwxyz0123456789+/"
  for (part = 1; part <= 12; part++) {
    text = ""
    for (i = 0; i < 80; i++) text = text substr(chars, int(rand() * 64) + 1, 1)
    file = sprintf("photos.part%02d", part)
    for (line = 1; line <= 50; line++) print substr(text, line) substr(text, 1, line - 1) > file
    close(file)
  }
}'
sha256sum photos.part?? > SHA256SUMS
# One character in the middle is another one now.
awk 'NR == 23 { c = substr($0, 41, 1); $0 = substr($0, 1, 40) (c == "x" ? "y" : "x") substr($0, 42) } { print }' photos.part07 > damaged
mv damaged photos.part07
touch -d '2026-12-21 16:40' photos.part??
touch -d '2026-12-21 16:20' SHA256SUMS
fix_owner
