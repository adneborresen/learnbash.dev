# shellcheck shell=bash
. /usr/local/lib/learnbash/check-lib.sh
need_script rename-photos.sh executable

# A folder of its own. Every photo says which one it is, so nothing can get lost unnoticed.
# Four runs: -n, for real, again with two new photos, and with something that isn't a folder.
# shellcheck disable=SC2016 # runs in the copy of the home folder
prepare='rm -rf "new photos"; mkdir -p "new photos/more.jpg"
  photo() { echo "$3" > "new photos/$2"; touch -d "$1" "new photos/$2"; }
  photo "2026-03-01 00:00:05" DSC_0101.JPG A
  photo "2026-02-28 23:59:50" z.jpg B
  photo "2026-03-01 10:00" "a cup.jpg" C
  photo "2026-03-01 09:30" "two  spaces.Jpg" D
  photo "2026-03-01 08:00" 2026-03-01_002.jpg E
  photo "2026-03-01 08:30" more.jpg/inside.jpg F
  photo "2026-03-01 08:30" jpg.txt G
  photo "2026-03-01 08:30" "not jpg" H
  shopt -s globstar dotglob
  look() { (cd "new photos" && for f in **; do [ -f "$f" ] && read -r photo < "$f" && echo "$f = $photo"; done); }
  n=0
  try() { n=$((n + 1)); ./rename-photos.sh "$@" > ".$n.out" 2> ".$n.err"; echo $? > ".$n.status"; look > ".$n.files"; }
  look > .0.files
  try -n "new photos"
  try "new photos"
  photo "2026-03-01 07:00" early.jpg I
  photo "2026-02-28 12:00" noon.JPG J
  try "new photos"' seconds=25 run_script rename-photos.sh no-such-folder
none=$status none_out=$out none_err=$err
load() { out=$(< "$sandbox/.$1.out") err=$(< "$sandbox/.$1.err") status=$(< "$sandbox/.$1.status"); }

plan='DSC_0101.JPG -> 2026-03-01_001.jpg
a cup.jpg -> 2026-03-01_004.jpg
two  spaces.Jpg -> 2026-03-01_003.jpg
z.jpg -> 2026-02-28_001.jpg'
lines_right() { # lines_right WHEN EXPECTED
  local line
  [ -n "$out" ] || fail "$1, the script prints nothing. There should be a line for each photo.${err:+  On the error output: ${err%%$'\n'*}}"
  [ "$(sort <<<"$out")" = "$2" ] && return
  while IFS= read -r line; do
    grep -qxF -- "$line" <<<"$out" || fail "$1, there should be a line: $line  The script printed: $(grep -F -- "${line%% -> *}" <<<"$out" | head -n 1 | grep . || echo "no line for this photo")"
  done <<<"$2"
  while IFS= read -r line; do
    [[ $line != 2026-03-01_002.jpg* ]] || fail "$1, a photo that is already called 2026-03-01_002.jpg should keep its name and not be mentioned. The script printed: $line"
    grep -qxF -- "$line" <<<"$2" || fail "$1, the script prints a line too many: ${line:-(an empty one)}"
  done <<<"$out"
  fail "$1, each photo should have exactly one line. There are $(wc -l <<<"$out")."
}
files_right() { # files_right WHEN EXPECTED: compares names and contents
  local line there
  there=$(< "$sandbox/.$n.files")
  [ "$there" = "$2" ] && return
  while IFS= read -r line; do
    grep -qF -- "= ${line##*= }" <<<"$there" || fail "$1, a photo is lost: the one that should be ${line% = *} now. Another one has overwritten it, or it isn't in the folder any more."
  done <<<"$2"
  while IFS= read -r line; do
    grep -qxF -- "$line" <<<"$there" || fail "$1, one file should be called ${line% = *}  Its name is: $(grep -F -- "= ${line##*= }" <<<"$there" | head -n 1 | sed 's/ = .$//')"
  done <<<"$2"
  fail "$1, there are files in the folder that don't belong there."
}
n=1; load 1
[ "$(< "$sandbox/.1.files")" = "$(< "$sandbox/.0.files")" ] || fail "With -n, the script should only show what it would do. But the files in the folder have changed."
lines_right "With -n" "$plan"
[ "$status" = 0 ] || fail "With -n, the lines are right, but the exit status is $status instead of 0."
n=2; load 2
files_right "After the first run" '2026-02-28_001.jpg = B
2026-03-01_001.jpg = A
2026-03-01_002.jpg = E
2026-03-01_003.jpg = D
2026-03-01_004.jpg = C
jpg.txt = G
more.jpg/inside.jpg = F
not jpg = H'
lines_right "Without -n" "$plan"
[ "$status" = 0 ] || fail "All photos have the right names, but the exit status is $status instead of 0."
n=3; load 3
files_right "After a second run with two new photos" '2026-02-28_001.jpg = B
2026-02-28_002.jpg = J
2026-03-01_001.jpg = A
2026-03-01_002.jpg = E
2026-03-01_003.jpg = D
2026-03-01_004.jpg = C
2026-03-01_005.jpg = I
jpg.txt = G
more.jpg/inside.jpg = F
not jpg = H'
lines_right "In a second run with two new photos" 'early.jpg -> 2026-03-01_005.jpg
noon.JPG -> 2026-02-28_002.jpg'

[ -z "$none_out" ] || fail "If the folder doesn't exist, nothing should come out on the normal output. This did: ${none_out%%$'\n'*}"
[ -n "$none_err" ] || fail "If the folder doesn't exist, there should be a message on the error output."
[ "$none" = 1 ] || fail "If the folder doesn't exist, the exit status should be 1. It was $none."
pass "In order, by date, and as many photos as before. You can let it loose on the real folder."
