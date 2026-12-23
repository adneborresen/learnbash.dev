# shellcheck shell=bash
. /usr/local/lib/learnbash/setup-lib.sh
cd "$LEARNER_HOME" || exit 1
cat > leftovers.sh <<'EOF'
#!/bin/bash
find /srv/photos -name '*.part'
EOF
chmod 755 leftovers.sh
fix_owner

# The shop's own folders can be read by everybody. The customers' folders belong to root.
mkdir -p "$EXPECTED"
photos=/srv/photos
mkdir -p "$photos"/shop/{lamps,kitchen,textiles} "$photos"/customers/c{1001..1036}
touch "$photos"/shop/lamps/{lm-401,lm-402,lm-410,lm-411}.jpg \
      "$photos"/shop/kitchen/{kt-301,kt-302,kt-340}.jpg \
      "$photos"/shop/textiles/{bd-101,bd-120,partner-logo}.jpg \
      "$photos"/shop/kitchen/kt-342.jpg.part \
      "$photos"/shop/lamps/lm-430.jpg.part \
      "$photos"/shop/textiles/bd-111.jpg.part
chmod 700 "$photos"/customers/*
printf '%s\n' "$photos"/shop/{kitchen/kt-342,lamps/lm-430,textiles/bd-111}.jpg.part > "$EXPECTED/found"
