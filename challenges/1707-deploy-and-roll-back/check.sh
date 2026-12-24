# shellcheck shell=bash
. /usr/local/lib/learnbash/check-lib.sh
need_script deploy.sh executable

# One run for all calls. After each one, .N.link says where ~/site/current leads
# and .N.list which releases there are. The check's own check-site.sh notes
# what was live when it was asked.
# shellcheck disable=SC2016 # runs in the copy of the home folder
prepare='cat > .check <<"END"
#!/bin/bash
(cd -P ~/site/current && pwd) > ~/.asked 2> /dev/null
[ -d "$1" ] && [ ! -e "$1/bad.txt" ] && exit
echo "This version is bad." >&2
exit 1
END
  chmod 755 .check; mv -f .check check-site.sh
  shopt -s nullglob
  n=0
  try() {
    ./deploy.sh "$@" > .$n.out 2> .$n.err; echo $? > .$n.status
    if [ ! -L site/current ]; then [ ! -e site/current ] || echo "no link"
    else (cd -P site/current 2> /dev/null && pwd) || echo "broken $(readlink site/current)"; fi > .$n.link
    list=(site/releases/*); echo "${list[*]##*/}" > .$n.list; n=$((n + 1))
  }
  mkdir -p "new version/pictures" broken locked
  echo new > "new version/index.html"; echo mug > "new version/pictures/mug one.txt"; echo hidden > "new version/.settings"
  echo x > broken/bad.txt; echo x > locked/index.html; echo x > locked/prices.txt; chmod 000 locked/prices.txt
  rm -rf site; try "new version/"
  rm -rf site; mkdir -p site/releases/{2,10}; ln -s releases/2 site/current; echo two > site/releases/2/index.html
  rm -f .asked; try "new version"; [ ! -f .asked ] || echo "$(<.asked)" > .before
  try broken; try locked
  rm -rf site/current; ln -s releases/10 site/current
  try --back; try --back' seconds=28 run_script deploy.sh nowhere
sandbox_link=$(readlink "$sandbox/site/current")
printf '%s' "$out" > "$sandbox/.6.out"
printf '%s' "$err" > "$sandbox/.6.err"
echo "$status" > "$sandbox/.6.status"

load() { # load N: the results of that call
  out=$(<"$sandbox/.$1.out") err=$(<"$sandbox/.$1.err") status=$(<"$sandbox/.$1.status")
  complaint=${err%%$'\n'*}
  complaint=${complaint:+  On the error output: ${complaint#*deploy.sh: }}
  [ "$1" != 6 ] || return 0
  link=$(<"$sandbox/.$1.link") list=$(<"$sandbox/.$1.list")
  link=${link#/home/learner/}
}
# leads_to NUMBER SITUATION
leads_to() {
  [ "$link" != "site/releases/$1" ] || return 0
  [ -n "$link" ] || fail "$2: ~/site/current should be a link to release $1, but it doesn't exist.$complaint"
  [ "$link" != "no link" ] || fail "$2: ~/site/current should be a symbolic link to release $1. It is a real file or folder."
  [[ $link != "broken "*"/$1" ]] || fail "$2: ~/site/current is a link to \"${link#broken }\", but it leads nowhere. If the path in a link doesn't begin with a /, it is followed from the folder that the link is in."
  [[ $link != "broken "* ]] || fail "$2: ~/site/current should lead to ~/site/releases/$1. It is a link to \"${link#broken }\", and that doesn't exist.$complaint"
  fail "$2: ~/site/current should lead to ~/site/releases/$1. It leads to ~/$link$complaint"
}
# says NUMBER SITUATION
says() {
  [ "$out" = "Live: release $1" ] || fail "$2: the script should print: Live: release $1  It printed: ${out:-nothing}$complaint"
  [ "$status" = 0 ] || fail "$2: everything is right, but the exit status is $status. It should be 0."
}

when="The first release, without a folder ~/site"
load 0
[ "$list" = 1 ] || fail "$when: ./deploy.sh \"new version/\" should make ~/site/releases/1. In ~/site/releases there is: ${list:-nothing}$complaint"
leads_to 1 "$when"
says 1 "$when"

when="There are releases 2 and 10, and 2 is live. After ./deploy.sh \"new version\""
load 1
[ ! -L "$sandbox/site/releases/2/11" ] || fail "$when, the link to release 11 is inside of release 2. ~/site/current leads to a folder, and ln has put the new link into that. The option -n stops it."
[ "$list" = "10 11 2" ] || fail "$when, there should be a release 11 as well. There are: ${list// /, }$complaint"
leads_to 11 "$when"
says 11 "$when"
missing=$(diff -r "$sandbox/new version" "$sandbox/site/releases/11" 2>&1)
missing=${missing%%$'\n'*}
[ -z "$missing" ] || fail "$when: release 11 should be a copy of the whole folder, with all folders and hidden files in it. It isn't: ${missing//"$sandbox"/'~'}"
[ -f "$sandbox/.before" ] || fail "$when, release 11 is live, but nobody has asked ~/check-site.sh whether it is good."
[ "$(<"$sandbox/.before")" = /home/learner/site/releases/2 ] || fail "Release 11 was live before ~/check-site.sh had looked at it. Customers would have seen it, good or not."

# stays N WHY: the call fails, and release 11 is live as before.
stays() {
  load "$1"
  leads_to 11 "$2, so release 11 should stay live"
  [ "$status" != 0 ] || fail "$2, and release 11 stays live. But the exit status is 0, as if all had gone well."
  [ "$status" = 1 ] || fail "$2, and release 11 stays live. The exit status should be 1. It was $status."
  [ "$list" = "10 11 2" ] || fail "$2, and release 11 stays live. But the bad release is still in ~/site/releases: ${list// /, }"
  [[ $out != *Live* ]] || fail "$2, but the script prints: $out"
  [ -n "$err" ] || fail "$2, but there is no message on the error output."
}
stays 2 "~/check-site.sh says no to the new version"
stays 3 "One file of the new version can't be copied"

when="Release 10 of 2, 10 and 11 is live. After ./deploy.sh --back"
load 4
leads_to 2 "$when"
says 2 "$when"
[ "$list" = "10 11 2" ] || fail "Going back should only change the link, but now there are only these releases: ${list// /, }"
when="Release 2 is live, and there is none with a lower number. After ./deploy.sh --back"
load 5
leads_to 2 "$when"
[[ $out != *Live* ]] || fail "$when, the script prints: $out"
[ -n "$err" ] || fail "$when, there should be a message on the error output."
[ "$status" = 1 ] || fail "$when, the exit status should be 1. It was $status."

load 6
[[ $err == *[Uu]sage:*"deploy.sh FOLDER | --back"* ]] || fail "There is no folder \"nowhere\". ./deploy.sh nowhere should print on the error output: Usage: ./deploy.sh FOLDER | --back  It printed: ${err:-nothing}"
[ "$status" = 2 ] || fail "There is no folder \"nowhere\". ./deploy.sh nowhere says how to use it, but ends with status $status. It should be 2."
[[ $sandbox_link == *releases/2 ]] || fail "There is no folder \"nowhere\", but ./deploy.sh nowhere has changed ~/site/current."
pass "Forward only when it's good, and back in a second. Friday afternoons have lost their terror."
