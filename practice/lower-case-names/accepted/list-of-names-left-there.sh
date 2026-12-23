cd ~/photos
ls > names.txt
for f in *; do mv -n -- "$f" "$(tr '[:upper:]' '[:lower:]' <<< "$f")"; done
