awk '/^END$/ { inside = 0 } inside { print } /^BEGIN$/ { inside = 1 }' ~/export.log > ~/drafts.txt
cat ~/drafts.txt
