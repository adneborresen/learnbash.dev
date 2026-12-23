# shellcheck shell=bash
. /usr/local/lib/learnbash/check-lib.sh
need_script invoices.sh executable

# Orders and a template of the check's own. The last order has no newline at its end.
orders='customer;product;pieces;price
Smith & Sons;Tea towel;3;8.35
Bar 7/8;Wine glass;120;4.25
Smith & Sons;Candles * "XL";10;1.20
Atelier Aalto;Bowl;1;0.45
Bar 7/8;Tray \ round;2;31.50'
template='   {CUSTOMER}, for {CUSTOMER}
No. {NUMBER}  * \new\ & old *

{ITEMS}
{TOTAL} EUR for {NUMBER}'
declare -A invoice # what the three invoices should be
invoice[first]='   Smith & Sons, for Smith & Sons
No. 998  * \new\ & old *

   3 x Tea towel                    25.05
  10 x Candles * "XL"               12.00
37.05 EUR for 998'
invoice[second]='   Bar 7/8, for Bar 7/8
No. 999  * \new\ & old *

 120 x Wine glass                  510.00
   2 x Tray \ round                 63.00
573.00 EUR for 999'
invoice[third]='   Atelier Aalto, for Atelier Aalto
No. 1000  * \new\ & old *

   1 x Bowl                          0.45
0.45 EUR for 1000'
# shellcheck disable=SC2016 # runs in the copy of the home folder
prepare='rm -rf invoices; printf "%s" "$orders" > orders.txt; printf "%s\n" "$template" > template.txt
  try() { ./invoices.sh "${@:2}" > .$1.out 2> .$1.err; echo $? > .$1.status; }
  try good 998; mv invoices .good; mkdir invoices; try word next; try none
  names=(invoices/*); echo "${names[*]}" > .left; mv orders.txt other.txt'
prepare="orders='$orders' template='$template'; $prepare" seconds=25 run_script invoices.sh 5

load() { # load NAME: the results of that call
  out=$(<"$sandbox/.$1.out") err=$(<"$sandbox/.$1.err") status=$(<"$sandbox/.$1.status")
}
last_out=$out last_err=$err last_status=$status
load good
complaint=${err%%$'\n'*}
complaint=${complaint:+  On the error output: ${complaint#*invoices.sh: }}

# compare WHERE WANT GOT: fails at the first line that differs.
compare() {
  local a b i want got
  [ "$2" != "$3" ] || return 0
  mapfile -t want <<<"$2"
  mapfile -t got <<<"$3"
  for i in "${!want[@]}"; do
    [ "${want[i]}" != "${got[i]-}" ] || continue
    read -r -a a <<<"${want[i]}"
    read -r -a b <<<"${got[i]-}"
    [ "${a[*]}" != "${b[*]}" ] || fail "$1, line $((i + 1)) has the right text, but not the right spaces. With a · for each space, it should be: ${want[i]// /·}  It is: ${got[i]// /·}"
    fail "$1, line $((i + 1)) should be: ${want[i]:-empty}  It is: ${got[i]:-empty}$complaint"
  done
  fail "$1, there is more than there should be: ${got[${#want[@]}]:-an empty line}"
}

shopt -s nullglob dotglob
files=("$sandbox"/.good/*)
names=("${files[@]##*/}")
[ "${#files[@]}" != 0 ] || fail "With ./invoices.sh 998 and orders from 3 customers, there should be 3 files in ~/invoices. There are none.$complaint"
want=(first:"998 Smith & Sons.txt" second:"999 Bar 7-8.txt" third:"1000 Atelier Aalto.txt")
for entry in "${want[@]}"; do
  name=${entry#*:}
  if [ ! -f "$sandbox/.good/$name" ]; then
    list=$(printf ', "%s"' "${names[@]}")
    fail "With ./invoices.sh 998, the ${entry%%:*} customer in the orders should get the invoice \"$name\". It isn't there. In ~/invoices there is: ${list#, }$complaint"
  fi
done
[ "${#files[@]}" = 3 ] || fail "The invoices for the 3 customers are there, but in ~/invoices there are ${#files[@]} files: ${names[*]}"
for entry in "${want[@]}"; do
  name=${entry#*:} text=${entry%%:*}
  compare "The invoice \"$name\", made with another template: in it" "${invoice[$text]}" "$(<"$sandbox/.good/$name")"
done
[ "$out" = "Invoices: 3, total: 610.50 EUR" ] || fail "The invoices are right. On the screen, there should be only: Invoices: 3, total: 610.50 EUR  There is: ${out:-nothing}"
[ -z "$err" ] || fail "The invoices are right, but there is an error message.$complaint"
[ "$status" = 0 ] || fail "The invoices are right, but the exit status is $status. It should be 0."

for call in none:"./invoices.sh, without a number," word:"./invoices.sh next"; do
  load "${call%%:*}"
  call=${call#*:}
  [[ $err == *[Uu]sage:*"invoices.sh FIRST_NUMBER"* ]] || fail "$call should print on the error output: Usage: ./invoices.sh FIRST_NUMBER  It printed: ${err:-nothing}"
  [ "$status" = 2 ] || fail "$call explains how to use it, but the exit status is $status. It should be 2."
done
[ "$(<"$sandbox/.left")" = "invoices/*" ] || fail "Without a proper number, no invoice should be written. But there is: $(<"$sandbox/.left")"
[[ $last_err == *orders.txt* ]] || fail "~/orders.txt doesn't exist. The error output should have a message with the name of the file. It has: ${last_err:-nothing}"
[ "$last_status" = 1 ] || fail "~/orders.txt doesn't exist, and the script says so. But the exit status is $last_status. It should be 1."
[ -z "$last_out" ] || fail "~/orders.txt doesn't exist, but the script still prints: ${last_out%%$'\n'*}"
pass "Every customer has an invoice, with the right name, the right number and the right sum."
