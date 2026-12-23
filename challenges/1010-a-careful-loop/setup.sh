# shellcheck shell=bash
. /usr/local/lib/learnbash/setup-lib.sh
cd "$LEARNER_HOME" || exit 1
mkdir -p letters/{complaints/2025,thanks,"to answer"}
printf 'Dear shop,\n\nthe kettle arrived without its lid.\n' > letters/complaints/kettle.TXT
printf 'Dear shop,\n\nthree of the six mugs were broken.\n' > "letters/complaints/broken mugs.TXT"
printf 'Dear shop,\n\nI still wait for my shelf.\n' > "letters/complaints/2025/Mrs Haas, shelf.TXT"
printf 'Dear shop,\n\nplease send the money back.\n' > letters/complaints/2025/$'Refund for\nMr Petrov.TXT'
printf 'Dear shop,\n\nthe lamp is lovely. Thank you.\n' > letters/thanks/lamp.TXT
printf 'Dear shop,\n\nthank you for the quick help.\n' > "letters/thanks/quick help.TXT"
printf 'Dear shop,\n\ndo you deliver to Malta?\n' > "letters/to answer/Malta?.TXT"
printf 'Answers go out on Fridays.\n' > letters/how-we-answer.txt
cat > fix-endings.sh <<'EOF'
#!/bin/bash
# Renames every .TXT file in a folder, and in the folders below it, to .txt.
for letter in $(find "$1" -type f -name '*.TXT'); do
  mv "$letter" "${letter%.TXT}.txt"
  echo "Renamed: $letter"
done
EOF
chmod 755 fix-endings.sh
fix_owner
