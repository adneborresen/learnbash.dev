cd ~/camera
find . -type f -iname '*.jpg' | while IFS= read -r f; do cp -- "$f" ~/album/"${f//\//-}"; done
