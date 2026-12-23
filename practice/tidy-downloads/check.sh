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
  shopt -s globstar dotglob
  look() { (cd "$1" && for f in **; do [ -f "$f" ] && read -r word < "$f" && echo "$f:$word"; done) > ".$n.files"; }
  dirs() { (cd "$1" && for f in *; do [ -d "$f" ] && echo "$f"; done) > ".$n.dirs"; }
  n=0
  try() { n=$((n + 1)); ./tidy.sh "$@" > ".$n.out" 2> ".$n.err"; echo $? > ".$n.status"; }
  try "my files"; look "my files"; dirs "my files"
  echo 17 > "my files/bill.pdf"; echo 18 > "my files/new.png"
  try "my files"; look "my files"
  try other; look other; dirs other' seconds=25 run_script tidy.sh tidy.sh
none=$status none_err=$err
load() { err=$(< "$sandbox/.$1.err") files=$'\n'$(< "$sandbox/.$1.files")$'\n'; }

at() { # at PLACE NUMBER WHAT: the file with that number is at that place
  local now
  [[ $files != *$'\n'"$1:$2"$'\n'* ]] || return 0
  now=$(grep -e ":$2\$" <<<"$files" | head -n 1)
  [ -n "$now" ] || fail "$3 is gone. It should be at $1 in the folder that is being sorted."
  fail "$3 should be at $1 in the folder that is being sorted. It is at ${now%:*}"
}
load 1
[[ $files == *$'\n'"pictures/a b.jpg:1"$'\n'* ]] || {
  [ ! -d "$sandbox/pictures" ] || fail "The subfolders belong in the folder that is being sorted. The script makes them in the folder where you start it."
  [ -z "$err" ] || [ -d "$sandbox/my files/pictures" ] || fail "For a folder called \"my files\", the script says: ${err%%$'\n'*}"
}
at "pictures/a b.jpg" 1 "\"a b.jpg\""
at pictures/SHOP.JPG 2 "SHOP.JPG"
at pictures/x.Jpeg 3 "x.Jpeg"
at pictures/y.png 4 "y.png"
at pictures/z.GIF 5 "z.GIF"
at documents/bill.pdf 6 "bill.pdf"
at documents/-list.txt 7 "-list.txt"
at documents/cv.docx 8 "cv.docx"
at archives/old.zip 9 "old.zip"
at archives/site.tar.gz 10 "site.tar.gz"
at data.csv 11 "data.csv, which has none of these endings,"
at jpg 12 "A file called just jpg, without a dot,"
at notes.txt.bak 13 "notes.txt.bak, which has none of these endings,"
at .secret.txt 14 "The hidden file .secret.txt"
at scans.pdf/page.jpg 15 "A folder called scans.pdf isn't a file: page.jpg, which is in it,"
at "*" 16 "A file called *"
[ "$(< "$sandbox/.1.dirs")" = $'archives\ndocuments\npictures\nscans.pdf' ] ||
  fail "There are other subfolders than pictures, documents and archives: $(grep -vxE 'archives|documents|pictures|scans\.pdf' "$sandbox/.1.dirs" | paste -s -d ' ')"
[[ $err != *"Already there"* ]] || fail "In a first run, nothing is there already, but the script says: ${err%%$'\n'*}"

load 2
at documents/bill.pdf 6 "On the second run there is a new bill.pdf. The older one"
at bill.pdf 17 "On the second run there is a new bill.pdf. It"
at pictures/new.png 18 "On the second run there is a new file new.png. It"
[[ $'\n'$err$'\n' == *$'\n'"Already there: bill.pdf"$'\n'* ]] ||
  fail "If the name is taken, the error output should say: Already there: bill.pdf  It says: ${err:-nothing}"
[ "$err" = "Already there: bill.pdf" ] || fail "On the second run, only bill.pdf is a problem. But the script also says: $(grep -vxF "Already there: bill.pdf" <<<"$err" | head -n 1)"

load 3
at song.mp3 20 "song.mp3, which has none of these endings,"
[ ! -s "$sandbox/.3.dirs" ] || fail "In a folder where nothing can be sorted, the script makes a subfolder it doesn't need: $(head -n 1 "$sandbox/.3.dirs")"

[ -n "$none_err" ] || fail "If the argument is a file, the script says nothing. There should be a message on the error output."
[ "$none" = 1 ] || fail "If the argument is a file, the exit status should be 1. It was $none."
pass "Everything in its place, twice in a row, and nothing lost."
