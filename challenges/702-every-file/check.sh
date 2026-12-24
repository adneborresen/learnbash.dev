# shellcheck shell=bash
. /usr/local/lib/learnbash/check-lib.sh
need_script add-returns.sh executable
line="Free returns within 30 days."

# Sets $added to the number of texts with the new line at the end, and $first
# to the first one without it. Every file had one line, "about: NAME", before.
look_at_texts() {
  local file name text
  added=0 first="" others=""
  for file in "$sandbox"/new-products/*; do
    name=${file##*/}
    text=$(<"$file")
    case $name in
      *.txt)
        if [ "$text" = "about: $name"$'\n'"$line" ]; then
          added=$((added + 1))
        else
          first=${first:-$name} was=${was-$text}
        fi ;;
      *) [ "$text" = "about: $name" ] || others=${others:-$name} ;;
    esac
  done
}
complaint() {
  local message=${err%%$'\n'*}
  printf '%s' "${message:+  The first error message: ${message#*add-returns.sh: }}"
}

# A day with new products.
# shellcheck disable=SC2016 # runs in the copy of the home folder
prepare='rm -rf new-products; mkdir new-products
  for f in "blue mug.txt" kettle.txt "tea set, 6 cups.txt" jug.txt kettle.jpg "jug.txt.old"; do echo "about: $f" > "new-products/$f"; done' \
  seconds=12 run_script add-returns.sh
look_at_texts
[ -z "$others" ] || fail "The line was also added to \"$others\". Only files whose names end in .txt should get it."
[ "$added" = 4 ] || {
  [ -n "$first" ] || fail "Some of the texts are gone. There were 4 files whose names end in .txt, and now there are $added."
  [[ $was != "$line" ]] || fail "In \"$first\" the new line is all that's left. It should be added below the text that was there."
  [[ $was != *"$line"*"$line"* ]] || fail "\"$first\" has the new line more than once. It should be added once to each file."
  [ "$was" = "about: $first" ] || fail "The last line of \"$first\" should be: $line  It is: ${was##*$'\n'}"
  other=$(find "$sandbox" -maxdepth 1 -type f -newer "$sandbox/new-products/kettle.jpg" -exec grep -lxF "$line" {} + | head -n 1)
  [ -z "$other" ] || fail "$added of 4 texts got the new line. A file called ~/${other##*/} has it now."
  fail "$added of 4 texts got the new line at the end. It's missing in \"$first\".$(complaint)"
}

# A day without.
prepare='rm -rf new-products; mkdir new-products; echo "about: tray.jpg" > new-products/tray.jpg' seconds=12 run_script add-returns.sh
[ ! -e "$sandbox/new-products/*.txt" ] || fail "All 4 texts get the line. But when there are no .txt files, the script makes one that is called *.txt. Test whether the file exists before you write to it."
look_at_texts
[ -z "$others" ] || fail "When there are no .txt files, the line is added to $others instead."
[ -z "$err" ] || fail "All 4 texts get the line. When there are no .txt files, the script should stay silent.$(complaint)"
pass "Every text gets the line, whatever its name, and an empty day stays empty."
