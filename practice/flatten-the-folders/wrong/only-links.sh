cd ~/camera
find . -type f -iname '*.jpg' | while IFS= read -r f; do f=${f#./}; ln -s "$PWD/$f" ~/album/"${f//\//-}"; done
