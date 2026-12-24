# shellcheck shell=bash
. /usr/local/lib/learnbash/check-lib.sh
need_script welcome.sh executable

run_script welcome.sh Priya Lisbon
[ "$out" = "Welcome, Sam! Your order ships to Bergen." ] && fail "./welcome.sh Priya Lisbon still welcomes Sam from Bergen. Use the arguments instead of the fixed words."
[ "$out" = "Welcome, Priya! Your order ships to Lisbon." ] || fail "./welcome.sh Priya Lisbon should print: Welcome, Priya! Your order ships to Lisbon.  It printed: ${out:-nothing}"

run_script welcome.sh Tomasz Oslo
[ "$out" = "Welcome, Tomasz! Your order ships to Oslo." ] || fail "It works for Priya, but ./welcome.sh Tomasz Oslo printed: ${out:-nothing}"

run_script welcome.sh "Ada Lovelace" "New  York"
[ "$out" = "Welcome, Ada Lovelace! Your order ships to New  York." ] || fail "With names that contain spaces it printed: ${out:-nothing}  Are the variables inside double quotes?"
pass "One script, any customer: names and cities now come from the command line."
