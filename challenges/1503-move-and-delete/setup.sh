# shellcheck shell=bash
. /usr/local/lib/learnbash/setup-lib.sh
cd "$LEARNER_HOME" || exit 1
rm /usr/bin/nano   # on this machine there is only vi
# Longer than the screen. Every label is there once, except the white bowl of 16 cm.
cat > labels.txt <<'EOF'
Cup, blue,, 0.2 l
Cup, blue, 0.3 l
Cup, green, 0.2 l
Cup, green, 0.3 l
Cup, white, 0.2 l
Cup, white, 0.3 l
Bowl, blue, 14 cm
Bowl, blue, 16 cm
Bowl, white, 14 cm
Bowl, white, 16 cm
Bowl, white, 16 cm
Bowl, white, 18 cm
Bowl, green, 16 cm
Plate, blue, 20 cm
Plate, blue, 26 cm
Plate, green, 20 cm
Plate, green, 26 cm
Plate, white, 20 cm
Plate, white, 26 cm
Plate, white, 31 cm
Saucer, blue
Saucer, green
Saucer, white
Jug, blue, 1.0 l
Jug, blue, 1.5 l
Jug, green, 1.0 l
Jug, white, 1.0 l
Jug, white, 1.5 l
Sugar bowl, blue
Sugar bowl, white
Milk jug, blue
Milk jug, white
Egg cup, blue
Egg cup, green
Egg cup, white
Tray, oak, small
Tray, oak, large
Teapot, blue, 0.6 l
Teapot, blue, 0.9 l
Teapot, white, 0.6 l
Teapot, white, 0.9 l
Teapot, green, 0.9 l
Teapot, green, 0.6 l
EOF
keep labels.txt
sed 's/,,/,/; 10d; $d' labels.txt > "$EXPECTED/after.txt"
fix_owner
