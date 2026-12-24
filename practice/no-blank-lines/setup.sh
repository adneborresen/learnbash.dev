# shellcheck shell=bash
. /usr/local/lib/learnbash/setup-lib.sh
cd "$LEARNER_HOME" || exit 1
# "~" stands for a space on lines that have nothing else, so that no editor removes them.
# Indented lines, a line with only 0, and the last line has no newline at its end.
tr '~' ' ' > count.txt <<'EOF'
Stock count, hall B

Shelf 1
  mugs, blue
  12
~~
  mugs, white
  0


Shelf 2
  door mats   (some are wet)
  41
~
  umbrellas
  7

Shelf 3
~~~~
  bamboo trays
  64

  tea towels, pack of 3
  240
~~

  lunch boxes
  0

Shelf 4
0

EOF
printf 'Counted by Bao and Priya' >> count.txt
keep count.txt
grep -v '^ *$' count.txt > "$EXPECTED/count-short.txt"
fix_owner
