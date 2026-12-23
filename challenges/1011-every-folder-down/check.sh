# shellcheck shell=bash
. /usr/local/lib/learnbash/check-lib.sh
need_script count-stock.sh executable

# Every depth adds its own digit, so the total shows which files were read.
# shellcheck disable=SC2016 # runs in the copy of the home folder
prepare='rm -rf trial; mkdir -p "trial/one/two  halls/three" trial/empty; cd trial
  echo 1 > a.count; echo 20 > one/b.count; echo 300 > "one/two  halls/c d.count"
  echo 4000 > "one/two  halls/three/e.count"; echo 50000 > one/a.count.old; echo 60000 > one/count; cd ..' \
  run_script count-stock.sh trial
want="Shelves: 4, items: 4321"
if [ "$out" != "$want" ]; then
  about="In a folder with 4 shelves at 4 different depths, it should print: $want  It printed: ${out:-nothing}"
  case $out in
    "Shelves: 0, items: 0") fail "$about  If the loop gets the names through a pipe, what it counts is lost after done." ;;
    "Shelves: 1, items: 1") fail "$about  That is only the file directly in the folder." ;;
    "Shelves: 1, items: 20") fail "$about  That is only the file exactly one folder down. Is ** switched on?" ;;
    "Shelves: 2, items: 21") fail "$about  Those are the files in the folder and one level below, but it goes on further down." ;;
    "Shelves: 3, items: 4320") fail "$about  Only the file directly in the folder is missing." ;;
    *[56]????) fail "$about  It has read a file whose name doesn't end in .count." ;;
  esac
  fail "$about"
fi
[ -z "$err" ] || fail "The total is right, but there is an error message as well: ${err%%$'\n'*}"

run_script --again count-stock.sh trial/empty
[[ $out == "Shelves: 0, items: 0" && -z $err ]] ||
  fail "For a folder without any .count file, it should print: Shelves: 0, items: 0  It printed: ${out:-nothing}${err:+  And an error: ${err%%$'\n'*}}"

run_script --again count-stock.sh "trial/one/two  halls"
[ "$out" = "Shelves: 2, items: 4300" ] ||
  fail "For the folder \"trial/one/two  halls\", with spaces in its name, it should print: Shelves: 2, items: 4300  It printed: ${out:-nothing}"
pass "Every shelf on every level, and a clean zero for the hall with the painters."
