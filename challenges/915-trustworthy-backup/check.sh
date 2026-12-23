# shellcheck shell=bash
. /usr/local/lib/learnbash/check-lib.sh
need_script backup.sh executable
shopt -s nullglob dotglob
in_tmp=(/tmp/*)

# One run for seven calls: three wrong ones, a folder with a file that can't
# be read (never backed up before), a folder whose name begins with a dash,
# one with an older backup that can't be copied to the end (files may only be
# 1 KB, so cp stops as on a full disk), and at the end one with an older
# backup and awkward names.
# shellcheck disable=SC2016 # runs in the copy of the home folder
prepare='rm -rf backups new kept "tools 2026" ./"-old desk"; mkdir -p .t {new,kept,./-old\ desk,"tools 2026"}
  for f in new/a new/b kept/a kept/c "./-old desk/one" "./-old desk/two"; do echo "now" > "$f.txt"; done; chmod 000 new/b.txt
  printf "%3000s\n" now > kept/b.txt
  for f in "wide saw.txt" "-r" "nails.txt"; do echo "now" > "tools 2026/$f"; done
  try() { local n=$1; shift; ./backup.sh "$@" > $n.out 2> $n.err; echo $? > $n.status; }
  export TMPDIR=$HOME/.t
  try none; try two new kept; try file new/a.txt
  try new new; try dash "-old desk"; mkdir -p backups; before=(backups/*); echo "${before[*]}" > names.txt
  mkdir -p backups/{kept,"tools 2026"}
  echo old | tee backups/kept/a.txt backups/kept/b.txt "backups/tools 2026/nails.txt" "backups/tools 2026/sold.txt" > /dev/null
  (ulimit -f 1; try kept kept); [ ! -d backups/kept ] || echo yes > kept.there' seconds=20 run_script backup.sh "tools 2026/"
good=$out good_status=$status good_err=${err%%$'\n'*}
good_err=${good_err:+  On the error output: ${good_err#*backup.sh: }}

elsewhere=("$sandbox"/.t/*)
for file in /tmp/*; do
  [[ " ${in_tmp[*]} " == *" $file "* ]] || { elsewhere+=("$file"); rm -rf "$file"; }
done
# load NAME: the results of that call.
load() {
  out=$(<"$sandbox/$1.out") err=$(<"$sandbox/$1.err") status=$(<"$sandbox/$1.status")
}

for call in none:"Without arguments" two:"With two arguments" file:"With a file instead of a folder"; do
  load "${call%%:*}"
  call=${call#*:}
  [[ $out != *"Backup complete"* ]] || fail "$call, the script still prints: ${out%%$'\n'*}"
  [[ $err == *[Uu]sage:*"backup.sh FOLDER"* ]] || fail "$call, the script should print on the error output: Usage: ./backup.sh FOLDER  It printed: ${err:-nothing}"
  [ "$status" = 2 ] || fail "$call, the script explains how to use it, but it ends with status $status. It should be 2."
done

# holds FOLDER CONTENTS FILE...: exactly these files, with these contents.
holds() {
  local folder=$sandbox/backups/$1 contents=$2 file files
  shift 2
  files=("$folder"/*)
  ((${#files[@]} == $#)) || return 1
  for file in "$@"; do
    [ -f "$folder/$file" ] && [ "$(<"$folder/$file")" = "$contents" ] || return 1
  done
}

if [ -f "$sandbox/kept.there" ] && [ ! -d "$sandbox/backups/kept" ]; then
  fail "The folder was given as \"tools 2026/\", with a slash at the end. Now all other backups are gone. What is the name of the backup in this case?"
fi

load dash
said=${out//$'\n'/ / }
if ! holds "-old desk" now one.txt two.txt; then
  err=${err%%$'\n'*}
  fail "A folder \"-old desk\" with two files, backed up for the first time: they should be in \"~/backups/-old desk\" afterwards. They aren't.${err:+ On the error output: ${err#*backup.sh: }}"
fi
if ! { [[ $out == *"Backup complete: 2 files"* ]] && [ "$status" = 0 ]; }; then
  fail "A folder with two files: the script should print Backup complete: 2 files and end with 0. It printed: ${said:-nothing}  It ended with $status."
fi

for name in new kept; do
  load "$name"
  [ "$name" = new ] && story="One of the files in a folder can't be read" || story="In one try, the disk is full before the whole folder is copied"
  [[ $out != *"Backup complete"* ]] || fail "$story, but the script still prints: ${out%%$'\n'*}"
  [ "$status" != 0 ] || fail "$story. The script doesn't say that the backup is complete, but it ends with status 0."
done
if ! holds kept old a.txt b.txt; then
  fail "$story, so there is no new backup. But the older one, which was complete, is no longer as it was."
fi
[[ " $(<"$sandbox/names.txt") " != *" backups/new "* ]] || fail "A folder is backed up for the first time, and one of its files can't be read. Half a backup is left in ~/backups. It looks like a whole one."

tools=("$sandbox/backups/tools 2026"/*)
if ! { [ -f "$sandbox/backups/tools 2026/-r" ] && [ -f "$sandbox/backups/tools 2026/wide saw.txt" ]; }; then
  fail "A folder \"tools 2026\", given with a slash at the end, holds \"wide saw.txt\", \"nails.txt\" and \"-r\". Afterwards ~/backups/tools 2026 holds: ${tools[*]##*/}$good_err"
fi
[ ! -e "$sandbox/backups/tools 2026/sold.txt" ] || fail "A file that was deleted from the folder long ago is still in its new backup. The new backup should take the place of the old one."
holds "tools 2026" now "wide saw.txt" nails.txt -r || fail "There was an older backup of \"tools 2026\". Afterwards the backup should hold just the three files of now. It holds: ${tools[*]##*/}"
if ! { [ "$good" = "Backup complete: 3 files" ] && [ "$good_status" = 0 ]; }; then
  fail "A folder with three files: the script should print Backup complete: 3 files and end with 0. It printed: ${good:-nothing}  It ended with $good_status.$good_err"
fi

[ "${#elsewhere[@]}" = 0 ] || fail "All backups are right, but the script leaves scratch files behind: ${elsewhere[0]##*/}"
for file in "$sandbox"/backups/*; do
  case ${file##*/} in "-old desk" | kept | "tools 2026") ;; *) fail "All backups are right, but something else is left in ~/backups: ${file##*/}" ;; esac
done
pass "A whole backup or none, and never a wrong word about it. This is a script you can trust."
