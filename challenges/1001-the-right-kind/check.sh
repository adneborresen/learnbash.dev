# shellcheck shell=bash
. /usr/local/lib/learnbash/check-lib.sh
given=$(number_answer) || fail "$given"
case $given in
  16) pass "16 documents for Ms Haddad, and not a single folder among them." ;;
  22) fail "22 is right for capitals and small letters, but some of these 22 are folders. Only files count." ;;
  14) fail "14 includes folders, and it misses the names with a capital letter." ;;
  15) fail "15 is nearly all of them. One name is written in capitals from the first letter to the last." ;;
  10) fail "These 10 are files, but only the ones written in small letters. Contract-silva.pdf counts too." ;;
  6) fail "6 is the number of folders with that word in their name. You need the files." ;;
  30) fail "30 is the number of all files in ~/office. Count only those with contract in their name." ;;
  11) fail "11 files have a name that begins with contract. In some names the word comes later." ;;
  19 | 25) fail "That also counts files that only lie in a folder called contracts. The word has to be in the file's own name." ;;
esac
fail "It isn't $given. Look at the list before you count it: every line should be a file with contract in its own name, in capitals or not."
