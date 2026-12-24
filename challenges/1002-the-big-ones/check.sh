# shellcheck shell=bash
. /usr/local/lib/learnbash/check-lib.sh
cd "$LEARNER_HOME" || exit 1
declare -A belongs=() count=() seen=()
for list in too-big ready; do
  [ -f "$list.txt" ] || fail "There is no ~/$list.txt yet."
  while IFS= read -r file; do belongs[$file]=$list; done < "$EXPECTED/$list.txt"
  count[$list]=0
done

for list in too-big ready; do
  [ -s "$list.txt" ] ||
    fail "~/$list.txt is empty: no file passed that test. Remember that find rounds sizes up to whole units before it compares."
  while IFS= read -r file || [ -n "$file" ]; do
    [ -n "$file" ] || continue
    # The path as seen from ~/receipts, however the search began.
    file=${file#"$LEARNER_HOME"/} file=${file#"~/"} file=${file#./} file=${file#receipts/}
    if [ "$file" = receipts ] || [ -d "receipts/$file" ]; then
      fail "~/$list.txt has a folder in it: $file. Only the scans are wanted."
    fi
    [[ $file == */* ]] || fail "~/$list.txt should have the path of each file, with its folder. This line has none: $file"
    case ${belongs[$file]-} in
      '') fail "~/$list.txt has a line that isn't the path of a scan in ~/receipts: $file" ;;
      "$list") ;;
      *)
        [ $list = ready ] && relation="more" || relation="less"
        fail "$file is in ~/$list.txt, but it has $(stat -c %s "receipts/$file") bytes. That is $relation than 1 MiB." ;;
    esac
    [ -z "${seen[$file]-}" ] || fail "~/$list.txt has more than one line for $file. Each file should be there once."
    seen[$file]=1 count[$list]=$((count[$list] + 1))
  done < "$list.txt"
  all=0 missing=""
  for file in "${!belongs[@]}"; do
    [ "${belongs[$file]}" = $list ] || continue
    all=$((all + 1))
    [ -n "${seen[$file]-}" ] || missing=$file
  done
  [ -z "$missing" ] || fail "~/$list.txt has ${count[$list]} of the $all files that belong there. Missing, for example: $missing"
done
pass "17 receipts can go to the tax adviser, 7 need a second scan, and none is forgotten."
