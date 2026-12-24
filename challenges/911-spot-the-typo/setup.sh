# shellcheck shell=bash
. /usr/local/lib/learnbash/setup-lib.sh
cd "$LEARNER_HOME" || exit 1
mkdir today archive
printf 'web 1041 teapot\nweb 1042 candle\n' > today/web.txt
printf 'phone 1043 desk lamp\n' > today/phone.txt
printf 'shop 1044 mug\nshop 1045 blanket\nshop 1046 bowl\n' > today/shop.txt
cat > close-day.sh <<'EOF'
#!/bin/bash
# Closes the day: moves all orders of today to the archive.
cat ~/today/*.txt > ~/archive/day.txt
rm ~/today/*.txt

orders=$(wc -l < ~/archive/day.txt)
if (( orders > 5 ))
  echo "A good day: $orders orders."
else
  echo "Orders today: $orders"
fi

for desk in web phone shop; do
  grep "^$desk " ~/archive/day.txt > ~/archive/"$desk.txt"
  echo "Archived: $desk"

echo "The day is closed. Good night!
EOF
chmod 755 close-day.sh
fix_owner
