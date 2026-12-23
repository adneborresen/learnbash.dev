cd ~/camera
find . -type f -iname '*.jpg' | while IFS= read -r f; do f=${f#./}; mv -- "$f" ~/album/"${f//\//-}"; done
