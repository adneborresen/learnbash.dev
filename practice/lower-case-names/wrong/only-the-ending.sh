cd ~/photos
for f in *.JPG; do mv -n -- "$f" "${f%.JPG}.jpg"; done
