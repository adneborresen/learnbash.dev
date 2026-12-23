cd ~/manuals
find . -maxdepth 1 -type f -name '* *' | while IFS= read -r f; do mv "$f" "${f// /-}"; done
