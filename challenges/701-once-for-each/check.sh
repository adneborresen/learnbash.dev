# shellcheck shell=bash
. /usr/local/lib/learnbash/check-lib.sh
unchanged notice.txt || fail "~/notice.txt has changed. Press Reset to get it back; only ~/post.sh needs a change."
need_script post.sh executable

# The check starts with empty folders for these six branches.
fresh='rm -rf branches; mkdir -p branches/{cork,leeds,lyon,porto,"the hague",turin}'

# Sets $there to the branches that have the notice now: "leeds, lyon".
look_in_branches() {
  local branch
  there=
  for branch in "$sandbox"/branches/*; do
    [ ! -f "$branch/notice.txt" ] || there+=${there:+, }${branch##*/}
  done
}
complaint() {
  local line=${err%%$'\n'*}
  printf '%s' "${line:+  The first error message: ${line#*post.sh: }}"
}

prepare=$fresh seconds=12 run_script post.sh lyon porto leeds
look_in_branches
tried="After ./post.sh lyon porto leeds"
case $there in
  "leeds, lyon, porto") ;;
  lyon)
    [ -f "$sandbox/notice.txt" ] || fail "$tried, only lyon has the notice, and ~/notice.txt is gone. Every branch needs a copy of it."
    [[ $out != *"Posted: "*"Posted: "* ]] || fail "$tried, only lyon has the notice, although the script printed \"Posted: \" more than once. Which name is in the line with cp?"
    fail "$tried, only lyon has the notice. The commands have to run for the other two names as well." ;;
  leeds) fail "$tried, only leeds has the notice, the last of the three. Are both commands between do and done?" ;;
  "") fail "$tried, none of the three branches has the notice in its folder.$(complaint)" ;;
  *) fail "$tried, the notice should be in the folders of these three. It is in: $there" ;;
esac
[ "$out" = $'Posted: lyon\nPosted: porto\nPosted: leeds' ] ||
  fail "All three branches have the notice. The script should also print one line for each, in the same order: Posted: lyon, Posted: porto, Posted: leeds. It printed: ${out//$'\n'/, }"

prepare=$fresh seconds=12 run_script post.sh "the hague" cork
look_in_branches
tried='After ./post.sh "the hague" cork'
[ "$there" = "cork, the hague" ] || {
  [ "$there" != cork ] || fail "$tried, only cork has the notice. The name with a space has to stay in one piece."
  fail "It works for lyon, porto and leeds. $tried, the notice is in: ${there:-no folder}$(complaint)"
}
[ "$out" = $'Posted: the hague\nPosted: cork' ] ||
  fail "$tried, both have the notice. The two lines should be: Posted: the hague, Posted: cork. They are: ${out//$'\n'/, }"
pass "One command, any number of branches: each gets its copy."
