for f in ~/sales/*.txt; do mv -n "$f" "${f%.*}.csv"; done
