sed -i -e 's/^cd .*/cd ~\/shop\/data\/ || exit 1/' -e 's/^find.*/tar -czf "$archive" ./' ~/backup.sh
