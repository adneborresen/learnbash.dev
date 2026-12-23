cd ~/photos
for f in *; do [ -e "${f,,}" ] || mv -- "$f" "${f,,}"; done
ls
