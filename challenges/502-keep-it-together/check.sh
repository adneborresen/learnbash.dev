# shellcheck shell=bash
. /usr/local/lib/learnbash/check-lib.sh
name="Nguyen Thi Lan"
customers=$LEARNER_HOME/customers

unchanged contract.txt || fail "~/contract.txt changed or is gone. Press Reset, then make a copy of it."

# Folders with only part of the name, in the places where a split name ends up.
pieces=()
for place in "$customers" "$LEARNER_HOME" "$customers/$name"; do
  for piece in Nguyen Thi Lan; do
    [ -e "$place/$piece" ] && pieces+=("${place/#"$LEARNER_HOME"/"~"}/$piece")
  done
done

if [ ! -d "$customers/$name" ]; then
  ((${#pieces[@]} > 1)) && fail "The name fell apart: there is ${pieces[0]} and ${pieces[1]}, but no folder with her full name. Put double quotes around the variable."
  [ -e "$customers/\$customer" ] && fail "~/customers has a folder named \$customer. Single quotes keep Bash from filling in the value; use double quotes."
  [ -e "$customers/\"$name\"" ] && fail "The folder's name has quotes in it. One pair around the name is enough; Bash takes it off again."
  [ -e "$LEARNER_HOME/$name" ] && fail "\"$name\" is in your home folder. It belongs in ~/customers."
  ((${#pieces[@]} > 0)) && fail "There is ${pieces[0]}, but no folder with her full name. Does echo \"\$customer\" print all of it?"
  [ -e "$customers/contract.txt" ] && fail "contract.txt landed in ~/customers itself, so \$customer was empty. What does echo \"\$customer\" print?"
  fail "There is no folder \"$name\" in ~/customers yet."
fi

copy=$customers/$name/contract.txt
if [ ! -f "$copy" ]; then
  [ -f "$customers/$name/contract.txt/contract.txt" ] && fail "contract.txt should be a file in her folder, not a folder."
  fail "Her folder is there. The copy of contract.txt in it is still missing."
fi
same_text "$copy" "$EXPECTED/contract.txt" || fail "The contract in her folder differs from ~/contract.txt. Copy it again."
shopt -s nullglob dotglob
for piece in "${pieces[@]}"; do
  path=${piece/#"~"/"$LEARNER_HOME"}
  [ -d "$path" ] || fail "Her folder is right. An earlier attempt left the file $piece behind. Remove it with rm."
  inside=("$path"/*)
  ((${#inside[@]} == 0)) || fail "Her folder is right. An earlier attempt left $piece behind, with ${inside[0]##*/} in it. First remove what is in it, then the folder: rm $piece/${inside[0]##*/}  and  rmdir $piece"
done
((${#pieces[@]} == 0)) || fail "Her folder is right. An earlier attempt left ${pieces[*]} behind. Remove the empty folders with rmdir, for example: rmdir ${pieces[0]}"
pass "One customer, one folder. Her name stayed in one piece."
