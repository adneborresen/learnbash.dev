# shellcheck shell=bash
. /usr/local/lib/learnbash/setup-lib.sh
cd "$LEARNER_HOME" || exit 1
mkdir -p projects/website/css projects/website/images/products/{2024,2025} "projects/logo ideas" \
  projects/catalogue/drafts/old/older projects/catalogue/pages "projects/photo tool/cache/small" \
  "projects/photo tool/uploads" projects/archive/2025/{january,february} projects/app/{src,tests/data}
printf '<h1>Shop</h1>\n' > projects/website/index.html
printf 'cover: blue\n' > projects/catalogue/pages/01.txt
printf 'print("hello")\n' > projects/app/src/main.txt
# Folders with only an empty or a hidden file aren't empty.
: > "projects/photo tool/uploads/.keep"
: > projects/archive/2025/january/done
ln -s website projects/current
mkdir -p "$EXPECTED"
cat > "$EXPECTED/tree" <<'EOF'
d .
d app
d app/src
d archive
d archive/2025
d archive/2025/january
d catalogue
d catalogue/pages
d photo tool
d photo tool/uploads
d website
f app/src/main.txt
f archive/2025/january/done
f catalogue/pages/01.txt
f photo tool/uploads/.keep
f website/index.html
l current
EOF
fix_owner
