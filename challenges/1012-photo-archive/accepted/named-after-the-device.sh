mkdir -p ~/archive/{2024,2025,2026}
cd ~/cards
find . -name previews -prune -o -type f -iname '*.jpg' -print0 | while IFS= read -r -d '' p; do n=${p##*/}; d=${p#./}; d=${d%/*}; mv -v "$p" ~/archive/"${n:0:4}/${n%.*} (${d//\//, }).jpg"; done
