sed -i 's/^find.*/tar -czf "$archive" data/' ~/backup.sh
./backup.sh
