cat > ~/tidy.sh <<'EOF'
#!/bin/bash
cd ~/inbox || exit 1
sort_out() {
  for f in *."$1"; do
    [ -f "$f" ] || continue
    base=${f%.*}
    target=$2/$f
    for ((n = 2; ; n++)); do
      [ -e "../$target" ] || break
      target="$2/$base-$n.$1"
    done
    mv -n "$f" "../$target" && echo "$f -> $target" >> ../moved.txt
  done
}
: > ../moved.txt
sort_out pdf documents
sort_out jpg pictures
sort_out png pictures
echo "Moved: $(wc -l < ../moved.txt)"
EOF
chmod +x ~/tidy.sh
