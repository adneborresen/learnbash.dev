# shellcheck shell=bash
. /usr/local/lib/learnbash/setup-lib.sh
cd "$LEARNER_HOME" || exit 1
mkdir -p downloads/documents downloads/holiday.zip
cd downloads || exit 1
for name in IMG_2041.JPG "blue mug.jpg" teapot.jpeg logo.png wave.gif invoice-0815.pdf "Contract (signed).PDF" \
  "to do.txt" offer.docx photos.zip site.tar.gz prices.csv setup.bin README .hidden.pdf holiday.zip/beach.jpg; do
  printf 'this is %s\n' "$name" > "$name"
done
echo "the map of the old warehouse" > documents/map.pdf
echo "the map of the new warehouse" > map.pdf
cd ..
cat > tidy.sh <<'EOF'
#!/bin/bash
# Usage: ./tidy.sh FOLDER
EOF
chmod 755 tidy.sh
fix_owner
