# shellcheck shell=bash
. /usr/local/lib/learnbash/check-lib.sh
need_script kinds.sh executable

# One run for all cases, with folders of its own. Case N leaves its output in .N.out, .N.err and .N.status.
# shellcheck disable=SC2016 # runs in the copy of the home folder
prepare='rm -rf "new files.out" "to sort"; mkdir -p "new files.out/drafts.txt" "to sort/empty"
  (cd "new files.out" && touch 1.txt 2.TXT 3.txt 4.txt 5.Txt "6 .txt" 7.txt 8.txt 9.txt 10.txt a.pdf b.b.pdf c.c.c.csv "d d.csv" LICENSE Makefile .hidden.pdf .profile x.tar.gz drafts.txt/no.txt)
  n=0
  try() { n=$((n + 1)); ./kinds.sh "$@" > ".$n.out" 2> ".$n.err"; echo $? > ".$n.status"; }
  try "new files.out"; try "to sort/empty"; try kinds.sh' seconds=20 run_script kinds.sh
none=$status none_out=$out none_err=$err
load() { out=$(< "$sandbox/.$1.out") err=$(< "$sandbox/.$1.err") status=$(< "$sandbox/.$1.status"); }

load 1
[ -n "$out" ] || fail "For a folder called \"new files.out\", with 17 files in it, the script prints nothing.${err:+  On the error output: ${err%%$'\n'*}}"
[ "$out" = "${out,,}" ] || fail "Capital and small letters should be the same kind, and be shown as small ones. The script lists: $(grep -m 1 '[A-Z]' <<<"$out")"
mapfile -t lines <<<"$out"
declare -A want=([txt]=10 [csv]=2 [none]=2 [pdf]=2 [gz]=1) seen=()
order=""
for line in "${lines[@]}"; do
  read -r number kind rest <<<"$line"
  [[ $number =~ ^[0-9]+$ && -n $kind && -z $rest ]] || fail "Each line should be a number and an ending, such as: 12 jpg  This line is different: ${line:-(empty)}"
  case $kind in
    tar.gz) fail "x.tar.gz should count as gz, what comes after the last dot. The script says: $line" ;;
    b.pdf | c.c.csv) fail "In a name with several dots, only what comes after the last one counts. The script says: $line" ;;
  esac
  [ -n "${want[$kind]-}" ] || fail "The test folder has a kind \"$kind\", says the script. There are only txt, csv, none, pdf and gz in it (the folder is called \"new files.out\")."
  [ -z "${seen[$kind]-}" ] || fail "The ending $kind has more than one line."
  seen[$kind]=1
  if [ "$number" != "${want[$kind]}" ]; then
    hint=""
    if [ "$kind" = pdf ] && [ "$number" = 3 ]; then hint=" A hidden file, .hidden.pdf, doesn't count."; fi
    if [ "$kind" = txt ] && [ "$number" -gt 10 ]; then hint=" A subfolder drafts.txt, and what is in it, doesn't count."; fi
    fail "In a folder with ${want[$kind]} files of the kind $kind, the script counts $number.$hint"
  fi
  order+="$kind "
done
for kind in txt none csv pdf gz; do
  [ -n "${seen[$kind]-}" ] || fail "The test folder has ${want[$kind]} of the kind $kind, but there is no line for it."
done
[ "$order" = "txt csv none pdf gz " ] || fail "The numbers are right: 10 txt, 2 csv, 2 none, 2 pdf, 1 gz. They should be in this order, but they came as: $order"
[ "$status" = 0 ] || fail "The numbers are right, but the script ends with exit status $status instead of 0."
load 2
[ -z "$out" ] || fail "For an empty folder, the script should print nothing. It printed: ${out%%$'\n'*}"

refuses() { # refuses HOW STATUS OUT ERR
  [ -z "$3" ] || fail "$1, nothing should come out on the normal output. This did: ${3%%$'\n'*}"
  [ -n "$4" ] || fail "$1, the script says nothing. There should be a message on the error output."
  [ "$2" = 1 ] || fail "$1, the exit status should be 1. It was $2."
}
load 3; refuses "If the argument is a file" "$status" "$out" "$err"
refuses "Without an argument" "$none" "$none_out" "$none_err"
pass "Every file in the right pile, and the biggest pile first."
