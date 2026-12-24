cd ~/photos
for f in *[A-Z]*; do mv --backup=numbered -- "$f" "${f,,}"; done
