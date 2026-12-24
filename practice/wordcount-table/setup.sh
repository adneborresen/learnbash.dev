# shellcheck shell=bash
. /usr/local/lib/learnbash/setup-lib.sh
cd "$LEARNER_HOME" || exit 1
cat > about-us.txt <<'EOF'
About us

We sell tea and everything that goes with it. The shop began in 2009 with one shelf,
eleven kinds of tea and a borrowed kettle. Today the shelf is a warehouse, the kettle
is ours, and the tea comes from forty gardens in nine countries.

Tea is simple: leaves, water and time. The water should be hot, the pot should be warm,
and the time should be yours. We test every tea ourselves before it goes on the shelf.
If we don't like it, it doesn't go into the shop.

Our cups, pots and trays are made by people we know. The potter lives next door, the
weaver sends the tea-towels from Porto, and the wooden trays are made of old floors.
EOF
cat > "house rules.txt" <<'EOF'
1. Whoever empties the pot fills the kettle.
2. The blue cup is Zofia's. The BLUE cup is always Zofia's.
3. Wet towels don't go back into the drawer.
4. The last one out turns off the kettle, the lights and the radio.
EOF
cat > top-words.sh <<'EOF'
#!/bin/bash
# Usage: ./top-words.sh NUMBER [FILE...]
EOF
chmod 755 top-words.sh
fix_owner
