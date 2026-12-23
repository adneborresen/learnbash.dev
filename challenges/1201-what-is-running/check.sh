# shellcheck shell=bash
. /usr/local/lib/learnbash/check-lib.sh
given=$(number_answer) || fail "$given"
case $given in
  4) pass "4 copies: one that the machine started, and three that colleagues added. One is enough." ;;
  6) fail "6 lines contain the word gate-bell. But not every one of these processes is the bell. What is the program in each line?" ;;
  5) fail "5 is one too many. One of these processes only has the word gate-bell in its command, but runs another program." ;;
  3) fail "3 copies belong to you. There is another one: the machine started it under another user name." ;;
  0) fail "There are some. ps alone only lists the processes of your own terminal." ;;
  1) fail "There is more than one. Look at the processes of all users, also those without a terminal." ;;
  2) fail "There are more than 2 copies. Look at the processes of all users, also those without a terminal." ;;
  871 | 1402 | 1866 | 2213 | 2290) fail "$given is the number of a single process, its PID. How many copies of gate-bell are there?" ;;
esac
fail "$given isn't the number of running copies of gate-bell. Count the lines in which it is the program that runs."
