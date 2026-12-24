# shellcheck shell=bash
. /usr/local/lib/learnbash/setup-lib.sh
cd "$LEARNER_HOME" || exit 1
mkdir -p photos/kitchen "photos/living room" photos/garden/2027/spring
echo "photo: a white mug" > photos/kitchen/mug.jpg
echo "photo: a desk lamp" > "photos/living room/desk.lamp.jpg"
echo "photo: a green watering can" > "photos/garden/2027/spring/watering can.v2.jpg"
cat > preview.sh <<'EOF'
#!/bin/bash
# Makes a copy of a photo for the website's preview.
cp "$1" "small-$1"
echo "Made small-$1"
EOF
chmod 755 preview.sh
fix_owner
