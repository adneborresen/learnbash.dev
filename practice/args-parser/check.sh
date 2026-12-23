# shellcheck shell=bash
. /usr/local/lib/learnbash/check-lib.sh
need_script join.sh executable

# One run for all cases, in the home folder with files of its own.
# Case N leaves its output in .N.out, .N.err and .N.status.
# shellcheck disable=SC2016 # runs in the copy of the home folder
prepare='echo one > a.txt; echo two > "b c.txt"; echo three > ./-v; echo four > ./-n.txt; echo old > kept.txt
  rm -rf ./*out.txt
  n=0
  try() { n=$((n + 1)); ./join.sh "$@" > ".$n.out" 2> ".$n.err"; echo $? > ".$n.status"; }
  try "b c.txt" a.txt
  try a.txt -v "b c.txt" -o "1 out.txt"
  try --output=2=out.txt -- -v a.txt -n.txt
  try a.txt -x -o 3out.txt
  try -v a.txt -o
  try a.txt missing.txt -o kept.txt' seconds=20 run_script join.sh -v -o 4out.txt
none=$status none_out=$out none_err=$err
load() { out=$(< "$sandbox/.$1.out") err=$(< "$sandbox/.$1.err") status=$(< "$sandbox/.$1.status"); }
in_line() { local text=${1//$'\n'/, }; echo "${text:-nothing}"; }

works() { # works HOW FILE|"" CONTENTS MESSAGES
  if [ -n "$2" ]; then
    [ -f "$sandbox/$2" ] || fail "$1 should write into the file \"$2\". There is no such file.${err:+  On the error output: ${err%%$'\n'*}}"
    [ -z "$out" ] || fail "$1 should write into the file, and nothing to the normal output. This came out: ${out%%$'\n'*}"
    out=$(< "$sandbox/$2")
  fi
  [ "$out" = "$3" ] || fail "$1 should write: $(in_line "$3")  It wrote: $(in_line "$out")${err:+  On the error output: ${err%%$'\n'*}}"
  if [ -n "$4" ]; then
    [ "$err" = "$4" ] || fail "$1 should say on the error output: $(in_line "$4")  It said: $(in_line "$err")"
  else
    [ -z "$err" ] || fail "$1 has no option -v, so the error output should be empty. It says: ${err%%$'\n'*}"
  fi
  [ "$status" = 0 ] || fail "$1 does the right thing, but ends with exit status $status instead of 0."
}
refuses() { # refuses HOW STATUS OUT ERR [WORD]
  [ -n "$4" ] || fail "$1: there should be a message on the error output. The script says nothing."
  [ -z "${5-}" ] || [[ $4 == *"$5"* ]] || fail "$1: the message should contain $5. It says: ${4%%$'\n'*}"
  [ "$2" = 2 ] || fail "$1: the exit status should be 2. It was $2."
  [ -z "$3" ] || fail "$1: nothing should come out on the normal output. This did: ${3%%$'\n'*}"
}
load 1; works './join.sh "b c.txt" a.txt' "" $'two\none' ""
load 2; works './join.sh a.txt -v "b c.txt" -o "1 out.txt"' "1 out.txt" $'one\ntwo' $'Adding a.txt\nAdding b c.txt'
load 3; works './join.sh --output=2=out.txt -- -v a.txt -n.txt' "2=out.txt" $'three\none\nfour' ""
load 4; refuses './join.sh a.txt -x -o 3out.txt, with an unknown option' "$status" "$out" "$err" -x
[ ! -e "$sandbox/3out.txt" ] || fail "If an option is unknown, the script should stop before it writes anything. But it has made the file 3out.txt."
load 5; refuses './join.sh -v a.txt -o, without a name after -o' "$status" "$out" "$err" -o
load 6; refuses './join.sh a.txt missing.txt -o kept.txt, with a file that does not exist' "$status" "$out" "$err" missing.txt
[ "$(< "$sandbox/kept.txt")" = old ] || fail "If one of the files is missing, the script should stop before it writes anything. But kept.txt, which existed before, has changed."
refuses './join.sh -v -o 4out.txt, without any files to join' "$none" "$none_out" "$none_err"
[ ! -e "$sandbox/4out.txt" ] || fail "If there are no files to join, the script should stop before it writes anything. But it has made the file 4out.txt."
pass "Any order, any name, and every mistake is noticed before it does harm."
