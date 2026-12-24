cd ~/photos
for f in *[A-Z]*; do mv -- "$f" "${f,,}"; done
