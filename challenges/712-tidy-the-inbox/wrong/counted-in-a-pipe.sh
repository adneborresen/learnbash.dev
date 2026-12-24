cat > ~/tidy.sh <<'EOF'
#!/bin/bash
put_into() {
  local new=$2 number=2
  while [ -e ~/"$1/$new" ]; do
    new=${2%"$3"}-$number$3
    number=$((number + 1))
  done
  mv "$2" ~/"$1/$new"
  echo "$2 -> $1/$new"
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
done | sort > ~/moved.txt
echo "Moved: $moved"
EOF
chmod u+x ~/tidy.sh
