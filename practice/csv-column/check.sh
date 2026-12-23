# shellcheck shell=bash
. /usr/local/lib/learnbash/check-lib.sh
need_script csvcol executable

# One run for all cases. Case N leaves its output in .N.out, .N.err and .N.status.
# shellcheck disable=SC2016 # runs in the copy of the home folder
prepare='mkdir -p "from excel"
  printf "%s\n" "list price,Price,price,total (EUR),stock" "1.00,2.00,3.00,4.00,5" "1.10,2.10,,4.10," "1.20, 2.20,3 20,4.20,007" > goods.csv
  printf "1.30,2.30,3.30,4.30,*" >> goods.csv
  printf "%s\r\n" "month,3,2,last" "May,x,y,first" "June,x2,y2," "July,x3,y3,third one" > "from excel/a b.csv"
  n=0
  try() { n=$((n + 1)); ./csvcol "$@" > ".$n.out" 2> ".$n.err"; echo $? > ".$n.status"; }
  try price goods.csv; try "total (EUR)" goods.csv; try stock goods.csv; try last "from excel/a b.csv"; try 2 "from excel/a b.csv"
  try list.price goods.csv; try price no-such.csv' seconds=20 run_script csvcol price
none=$status none_out=$out none_err=$err
load() { err=$(< "$sandbox/.$1.err") status=$(< "$sandbox/.$1.status") out=$(< "$sandbox/.$1.out"); }

gives() { # gives CASE HOW LINE...
  local how=$2 i=0 want got lines
  load "$1"
  shift 2
  mapfile -t lines <<<"$out"
  [ -n "$out" ] || fail "$how, the script prints nothing.${err:+  On the error output: ${err%%$'\n'*}}"
  [ "$out" != "${out//$'\r'/}" ] && fail "$how, there are Windows line endings in the output. You can see them with cat -A."
  for want in "$@"; do
    got=${lines[i]-(missing)}
    [ "$got" = "$want" ] || fail "$how, line $((i + 1)) should be: ${want:-(empty)}  It is: ${got:-(empty)}"
    i=$((i + 1))
  done
  ((${#lines[@]} == $#)) || fail "$how, there should be $# lines, one for each row. There are ${#lines[@]}."
  [ "$status" = 0 ] || fail "$how, the values are right, but the exit status is $status instead of 0."
}
refuses() { # refuses HOW WANTED_STATUS STATUS OUT ERR
  [ -z "$4" ] || fail "$1, nothing should come out on the normal output. This did: ${4%%$'\n'*}"
  [ -n "$5" ] || fail "$1, the script says nothing. There should be a message on the error output."
  [ "$3" = "$2" ] || fail "$1, the exit status should be $2. It was $3."
}
gives 1 'With ./csvcol price and a file with the columns "list price,Price,price,total (EUR),stock"' 3.00 "" "3 20" 3.30
gives 2 'With ./csvcol "total (EUR)" and the same file' 4.00 4.10 4.20 4.30
gives 3 'With ./csvcol stock, the last column of the same file' 5 "" 007 '*'
gives 4 'With ./csvcol last, the last column of a file with Windows line endings' first "" "third one"
gives 5 'With ./csvcol 2 and a file with the columns "month,3,2,last"' y y2 y3
load 6
refuses 'With ./csvcol list.price and a file that only has "list price"' 1 "$status" "$out" "$err"
[[ $err == *list.price* ]] || fail "With ./csvcol list.price, the message should contain the name that wasn't found. It says: ${err%%$'\n'*}"
load 7
refuses "If the file doesn't exist" 2 "$status" "$out" "$err"
refuses "Without a file" 2 "$none" "$none_out" "$none_err"
pass "Found by name, wherever the column is. The next export can have as many new ones as it likes."
