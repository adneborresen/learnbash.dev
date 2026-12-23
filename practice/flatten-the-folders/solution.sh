cd ~/camera
find . -type f -iname '*.jpg' | while IFS= read -r f; do f=${f#./}; cp -- "$f" ~/album/"${f//\//-}"; done
ls ~/album
