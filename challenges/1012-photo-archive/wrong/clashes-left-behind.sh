find ~/cards -type f -iname '*.jpg' ! -path '*/previews/*' -print0 | while IFS= read -r -d '' p; do n=${p##*/}; y=${n:0:4}; mkdir -p ~/archive/$y; t=~/archive/$y/$n; mv -n "$p" "$t"; done
