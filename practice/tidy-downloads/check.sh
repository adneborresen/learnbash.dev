# shellcheck shell=bash
. /usr/local/lib/learnbash/check-lib.sh
need_script tidy.sh executable

# A folder of its own; each file contains a word of its own. Runs: full folder, the same again with
# two new files, a folder where nothing can be sorted, and a file instead of a folder.
# shellcheck disable=SC2016 # runs in the copy of the home folder
prepare='rm -rf "my files" other pictures documents archives
  mkdir -p "my files/scans.pdf" other; cd "my files"
  echo 1 > "a b.jpg"; echo 2 > SHOP.JPG; echo 3 > x.Jpeg; echo 4 > y.png; echo 5 > z.GIF; echo 6 > bill.pdf
  echo 7 > "-list.txt"; echo 8 > cv.docx; echo 9 > old.zip; echo 10 > site.tar.gz; echo 11 > data.csv
  echo 12 > jpg; echo 13 > notes.txt.bak; echo 14 > .secret.txt; echo 15 > scans.pdf/page.jpg; echo 16 > "*"
  cd ..; echo 20 > other/song.mp3
  look() { (cd "$1" && find . -type d -o -type f -exec grep -H . {} + | sort) > "$2"; }
  dirs() { (cd "$1" && find . -mindepth 1 -maxdepth 1 -type d | sort) > "$2"; }
  n=0
  try() { n=$((n + 1)); ./tidy.sh "$@" > ".$n.out" 2> ".$n.err"; echo $? > ".$n.status"; }
  try "my files"; look "my files" .1.files; dirs "my files" .1.dirs
  echo 17 > "my files/bill.pdf"; echo 18 > "my files/new.png"
  try "my files"; look "my files" .2.files
  try other; look other .3.files; dirs other .3.dirs' seconds=20 run_script tidy.sh tidy.sh
none=$status none_err=$err
load() { out=$(< "$sandbox/.$1.out") err=$(< "$sandbox/.$1.err") status=$(< "$sandbox/.$1.status"); }

at() { # at CASE PLACE NUMBER WHAT: the file with that number is at that place
  local now
  grep -qxF -- "./$2:$3" "$sandbox/.$1.files" && return
  now=$(grep -e ":$3\$" "$sandbox/.$1.files" | head -n 1)
  now=${now#./}
  [ -n "$now" ] || fail "$4 is gone. It should be at $2 in the folder that is being sorted."
  fail "$4 should be at $2 in the folder that is being sorted. It is at ${now%:*}"
}
load 1
grep -qxF "./pictures/a b.jpg:1" "$sandbox/.1.files" || {
  [ ! -d "$sandbox/pictures" ] || fail "The subfolders belong into the folder that is being sorted. The script makes them in the folder where you start it."
  [ -z "$err" ] || [ -d "$sandbox/my files/pictures" ] || fail "For a folder called \"my files\", the script says: ${err%%$'\n'*}"
}
at 1 "pictures/a b.jpg" 1 "\"a b.jpg\""
at 1 pictures/SHOP.JPG 2 "SHOP.JPG"
at 1 pictures/x.Jpeg 3 "x.Jpeg"
at 1 pictures/y.png 4 "y.png"
at 1 pictures/z.GIF 5 "z.GIF"
at 1 documents/bill.pdf 6 "bill.pdf"
at 1 documents/-list.txt 7 "-list.txt"
at 1 documents/cv.docx 8 "cv.docx"
at 1 archives/old.zip 9 "old.zip"
at 1 archives/site.tar.gz 10 "site.tar.gz"
at 1 data.csv 11 "data.csv, which has none of these endings,"
at 1 jpg 12 "A file called just jpg, without a dot,"
at 1 notes.txt.bak 13 "notes.txt.bak, which has none of these endings,"
at 1 .secret.txt 14 "The hidden file .secret.txt"
at 1 scans.pdf/page.jpg 15 "A folder called scans.pdf isn't a file: page.jpg, which is in it,"
at 1 "*" 16 "A file called *"
[ "$(tr '\n' ' ' < "$sandbox/.1.dirs")" = "./archives ./documents ./pictures ./scans.pdf " ] ||
  fail "There are other subfolders than pictures, documents and archives: $(grep -vxE '\./(archives|documents|pictures|scans\.pdf)' "$sandbox/.1.dirs" | sed 's,^\./,,' | paste -s -d ' ')"
[[ $err != *"Already there"* ]] || fail "In a first run, nothing is there already, but the script says: ${err%%$'\n'*}"

load 2
at 2 documents/bill.pdf 6 "On the second run there is a new bill.pdf. The older one"
at 2 bill.pdf 17 "On the second run there is a new bill.pdf. It"
at 2 pictures/new.png 18 "On the second run there is a new file new.png. It"
[[ $'\n'$err$'\n' == *$'\n'"Already there: bill.pdf"$'\n'* ]] ||
  fail "If the name is taken, the error output should say: Already there: bill.pdf  It says: ${err:-nothing}"
[ "$err" = "Already there: bill.pdf" ] || fail "On the second run, only bill.pdf is a problem. But the script also says: $(grep -vxF "Already there: bill.pdf" <<<"$err" | head -n 1)"

load 3
at 3 song.mp3 20 "song.mp3, which has none of these endings,"
[ ! -s "$sandbox/.3.dirs" ] || fail "In a folder where nothing can be sorted, the script makes a subfolder it doesn't need: $(sed 's,^\./,,;q' "$sandbox/.3.dirs")"

[ -n "$none_err" ] || fail "If the argument is a file, the script says nothing. There should be a message on the error output."
[ "$none" = 1 ] || fail "If the argument is a file, the exit status should be 1. It was $none."
pass "Everything in its place, twice in a row, and nothing lost."
