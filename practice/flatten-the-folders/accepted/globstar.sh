cd ~/camera
shopt -s globstar nocaseglob
for f in **/*.jpg; do cp -- "$f" ~/album/"${f//\//-}"; done
