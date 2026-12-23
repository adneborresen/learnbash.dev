cd ~/projects
for _ in 1 2 3 4; do find . -mindepth 1 -type d | while IFS= read -r d; do [ -n "$(ls "$d" 2> /dev/null)" ] || rm -rf "$d"; done; done
