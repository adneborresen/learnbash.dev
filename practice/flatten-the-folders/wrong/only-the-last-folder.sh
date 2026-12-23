cd ~/camera
find . -type f -iname '*.jpg' | while IFS= read -r f; do d=$(dirname "$f"); cp "$f" ~/album/"$(basename "$d")-$(basename "$f")"; done
