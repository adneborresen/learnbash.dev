cd ~/photos
find . -type f -name '*[A-Z]*' -print0 | sort -zr | while IFS= read -r -d '' f; do new=$(tr 'A-Z' 'a-z' <<< "$f"); if [ ! -e "$new" ]; then mv "$f" "$new"; fi; done
