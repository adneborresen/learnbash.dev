cat > ~/tidy.sh <<'EOF'
#!/bin/bash
# Moves documents and pictures out of ~/inbox.

# put_into FOLDER FILE ENDING: moves the file under a name that is still free.
put_into() {
  local folder=$1 file=$2 ending=$3
  local new=$file number=2
  while [ -e ~/"$folder/$new" ]; do
    new=${file%"$ending"}-$number$ending
    number=$((number + 1))
  done
  mv "$file" ~/"$folder/$new"
  echo "$file -> $folder/$new"
}

cd ~/inbox
moved=0
for file in *; do
  case $file in
    *.pdf) put_into documents "$file" .pdf ;;
    *.jpg) put_into pictures "$file" .jpg ;;
    *.png) put_into pictures "$file" .png ;;
    *) continue ;;
  esac
  moved=$((moved + 1))
done > ~/moved.txt
echo "Moved: $moved"
EOF
chmod u+x ~/tidy.sh
./tidy.sh
cat ~/moved.txt
