cd ~/sales; for f in *.txt; do n=${f%txt}; mv -v -- "$f" "$n"csv; done
