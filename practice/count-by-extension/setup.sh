# shellcheck shell=bash
. /usr/local/lib/learnbash/setup-lib.sh
cd "$LEARNER_HOME" || exit 1
mkdir -p downloads/old.photos shop.new/css
touch downloads/{IMG_2041.JPG,IMG_2042.JPG,IMG_2050.jpg,"blue mug.jpg","mug (2).jpg",tray.jpg,teapot.jpeg} \
  downloads/{invoice-0815.pdf,"invoice 0816.pdf",Contract.PDF,map.pdf} \
  downloads/{notes.txt,"to do.txt",README,site.tar.gz,photos.zip,prices.v2.csv,.DS_Store} \
  downloads/old.photos/{kettle.jpg,scales.jpg} \
  shop.new/{index.html,about.html,style.css,shop.js,LICENSE,README,.htaccess} shop.new/css/print.css
cat > kinds.sh <<'EOF'
#!/bin/bash
# Usage: ./kinds.sh FOLDER
EOF
chmod 755 kinds.sh
fix_owner
