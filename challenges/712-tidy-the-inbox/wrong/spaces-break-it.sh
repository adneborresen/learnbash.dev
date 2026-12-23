cat > ~/tidy.sh <<'EOF'
#!/bin/bash
put_into() {
  local folder=$1 file=$2 ending=$3 number=2
  local new=$file
  while [ -e ~/$folder/$new ]; do
    new=${file%$ending}-$number$ending
    number=$((number + 1))
  done
  mv $file ~/$folder/$new
  echo "$file -> $folder/$new"
}
cd ~/inbox
moved=0
for file in *; do
  case $file in
    *.pdf) put_into documents $file .pdf ;;
    *.jpg) put_into pictures $file .jpg ;;
    *.png) put_into pictures $file .png ;;
    *) continue ;;
  esac
  moved=$((moved + 1))
done > ~/moved.txt
echo "Moved: $moved"
EOF
chmod u+x ~/tidy.sh
