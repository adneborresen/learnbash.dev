for f in ~/manuals/*; do test -f "$f" && mv -n "$f" "$(echo "$f" | tr ' ' '-')"; done 2> /dev/null
