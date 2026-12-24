# shellcheck shell=bash
. /usr/local/lib/learnbash/check-lib.sh
given=$(answer_trimmed)
given=${given#grep is }
case $given in
  "") fail "Type the path into the answer box first." ;;
  /usr/local/bin/grep) pass "Right: the copy in /usr/local/bin is found before the normal grep." ;;
  /usr/local/bin/grep[[:space:]]*) fail "The file is right. Enter only its path, without anything after it." ;;
  /bin/grep | /usr/bin/grep) fail "$given is the normal grep. On this machine another file with that name is found before it." ;;
  *alias* | *color* | grep) fail "That is the alias, a short name for a longer command. Which file does the grep inside it run?" ;;
  /usr/local/bin | /usr/local/bin/) fail "That is the right folder. Enter the full path of the file in it." ;;
  /*) fail "$given isn't what runs when you type grep here." ;;
  *) fail "Enter the full path of a file. It starts with /" ;;
esac
