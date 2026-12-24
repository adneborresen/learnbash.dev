cd ~/manuals
for f in *\ *; do [ -f "$f" ] && mv -- "$f" "${f// /-}"; done
ls
