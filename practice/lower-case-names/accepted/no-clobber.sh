cd ~/photos
for f in *[A-Z]*; do mv -n "$f" "${f,,}"; done
