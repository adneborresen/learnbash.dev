for f in ~/manuals/*\ *; do [ -f "$f" ] && mv "$f" "$(echo $f | tr ' ' '-')"; done
