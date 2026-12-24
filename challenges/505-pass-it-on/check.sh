# shellcheck shell=bash
. /usr/local/lib/learnbash/check-lib.sh
label=$LEARNER_HOME/label.txt
unchanged make-label.sh || fail "~/make-label.sh changed. Press Reset: the same program has to work for every branch."
[ -f "$label" ] || fail "There is no ~/label.txt yet, so make-label.sh hasn't been told the branch."

branch=$(head -n 1 "$label")
branch=${branch#From: branch }
[ "$(cat "$label")" = "From: branch $branch
Return address: Harbour Mugs, branch $branch, returns desk
Label made by make-label 2.3" ] || fail "~/label.txt isn't what make-label.sh writes. Run ./make-label.sh again and let it write the file."
[ "$branch" = Porto ] || fail "The program got a branch, but the label says \"$branch\". It should be Porto."
pass "The program knows its branch now: the label says Porto."
