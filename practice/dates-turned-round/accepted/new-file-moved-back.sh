awk '{ print gensub(/([0-9]{2})\/([0-9]{2})\/([0-9]{4})/, "\\3-\\2-\\1", "g") }' ~/events.txt > ~/new.txt
mv ~/new.txt ~/events.txt
