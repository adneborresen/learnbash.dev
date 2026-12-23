cat > ~/sort-photos.sh <<'EOF'
#!/bin/bash
shopt -s globstar nullglob
cd ~/cards || exit 1
n=0
for f in **/*.jpg **/*.JPG; do
  case $f in */previews/*) continue ;; esac
  n=$((n + 1))
  name=$(basename "$f")
  mkdir -p ../archive/"${name%%-*}"
  mv -n "$f" ../archive/"${name%%-*}/${name:0:10} photo $n.jpg"
done
EOF
bash sort-photos.sh
