cat > ~/sort-photos.sh <<'EOF'
#!/bin/bash
# Moves all photos from ~/cards to ~/archive, into a folder for each year.
find ~/cards -type f -iname '*.jpg' ! -path '*/previews/*' -print0 |
  while IFS= read -r -d '' photo; do
    name=${photo##*/}
    year=${name:0:4}
    mkdir -p ~/archive/"$year"

    # Look for a name that isn't taken yet.
    target=~/archive/$year/$name
    number=2
    while [ -e "$target" ]; do
      target=~/archive/$year/${name%.*}-$number.${name##*.}
      number=$((number + 1))
    done
    mv "$photo" "$target"
  done
EOF
chmod u+x ~/sort-photos.sh
./sort-photos.sh
find ~/archive -type f | sort
