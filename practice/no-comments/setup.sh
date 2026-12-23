# shellcheck shell=bash
. /usr/local/lib/learnbash/setup-lib.sh
cd "$LEARNER_HOME" || exit 1
# "~" stands for a space on lines that have nothing else.
tr '~' ' ' > shop.conf <<'EOF'
# shop.conf - settings of the web shop
#
# A line that starts with # is a comment. The program ignores it.

[server]
host = shop.example
port = 8080
#port = 80
timeout = 30    # seconds

    # Only the test server needs this:
    # debug = yes

[design]
~~
  # The colours of the logo
  colour = #336699
  background = #ffffff
  motto = "We're #1 in mugs"
  #motto = "Mugs and more"

[mail]
sender = orders@shop.example
# Ask Wanjiru before you change this address.
copy = archive@shop.example
~
  retries = 3
#
# End of the file
EOF
keep shop.conf
grep -vE '^ *(#|$)' shop.conf > "$EXPECTED/shop-short.conf"
fix_owner
