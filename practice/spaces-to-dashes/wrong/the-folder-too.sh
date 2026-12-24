cd ~/manuals
for f in *\ *; do mv -- "$f" "${f// /-}"; done
