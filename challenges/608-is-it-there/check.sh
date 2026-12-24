# shellcheck shell=bash
. /usr/local/lib/learnbash/check-lib.sh
need_script archive.sh executable

complaint() {
  local line=${err%%$'\n'*}
  printf '%s' "${line:+  The error: ${line#*archive.sh: }}$tilde"
}

# "~/archive" in quotes is an easy mistake, and its error messages don't explain it.
tilde=
if grep -q "^[^#]*[\"']~/" "$LEARNER_HOME/archive.sh"; then
  tilde="  In quotes, ~ doesn't stand for your home folder. Write ~/archive without them."
fi

# A machine without ~/archive.
prepare='rm -rf archive; echo 318 > "invoice 0318.txt"' run_script archive.sh "invoice 0318.txt"
[ ! -f "$sandbox/archive" ] || fail "Without a folder ~/archive, the script still makes a file called archive instead of a folder."
[ -d "$sandbox/archive" ] || fail "If there is no folder ~/archive yet, the script should create it. After ./archive.sh \"invoice 0318.txt\" it isn't there.$(complaint)"
[ -f "$sandbox/archive/invoice 0318.txt" ] || fail "After ./archive.sh \"invoice 0318.txt\", the file isn't in ~/archive. It printed: ${out:-nothing}$(complaint)"
[ "$out" = "Archived: invoice 0318.txt" ] || fail "\"invoice 0318.txt\" is in the archive now. The script should print: Archived: invoice 0318.txt  It printed: ${out:-nothing}"
[ -z "$err" ] || fail "It works without a folder ~/archive, but not silently: ${err%%$'\n'*}"

# With ~/archive: a folder, a name that doesn't exist, and at the end a file.
# shellcheck disable=SC2016 # runs in the copy of the home folder
prepare='rm -rf archive; mkdir -p archive invoices-2025; echo 317 > invoice-0317.txt; rm -f lost.txt
  for n in invoices-2025 lost.txt; do ./archive.sh "$n" 2>&1; echo @; done' seconds=10 run_script archive.sh invoice-0317.txt
[[ $out$err != *"File exists"* ]] || {
  hint="  Only create it if it isn't there."
  fail "It works on a new machine. But when the folder ~/archive is already there, mkdir complains.${tilde:-$hint}"
}
folder=${out%%@*} rest=${out#*@$'\n'}
missing=${rest%%@*} file=${rest#*@$'\n'}
folder=${folder%$'\n'} missing=${missing%$'\n'}
[ "$folder" = "Not a file: invoices-2025" ] || fail "invoices-2025 is a folder, so ./archive.sh invoices-2025 should print: Not a file: invoices-2025  It printed: ${folder:-nothing}"
[ "$missing" = "Not a file: lost.txt" ] || fail "For a file that doesn't exist, ./archive.sh lost.txt should print: Not a file: lost.txt  It printed: ${missing:-nothing}"
[ ! -e "$sandbox/archive/invoices-2025" ] || fail "invoices-2025 is a folder, but it ended up in the archive."
[ -z "$err" ] || fail "When ~/archive is already there, the script complains: ${err%%$'\n'*}"
[ -f "$sandbox/archive/invoice-0317.txt" ] || fail "When ~/archive is already there, invoice-0317.txt doesn't get into it."
[ "$file" = "Archived: invoice-0317.txt" ] || fail "invoice-0317.txt is in the archive, but the script printed: ${file:-nothing}"
pass "It looks first: files are archived, folders and wrong names are not, and the folder is always there."
