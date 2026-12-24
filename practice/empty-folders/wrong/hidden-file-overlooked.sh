find ~/projects -mindepth 1 -depth -type d | while IFS= read -r d; do [ -n "$(ls "$d")" ] || rm -r "$d"; done
