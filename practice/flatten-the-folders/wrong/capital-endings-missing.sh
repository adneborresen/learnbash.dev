cd ~/camera
find . -type f -name '*.jpg' | while IFS= read -r f; do f=${f#./}; cp -- "$f" ~/album/"${f//\//-}"; done
