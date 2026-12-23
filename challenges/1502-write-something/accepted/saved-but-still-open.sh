{ printf '0i2027-01-14 Door does not close, Omar has been told\n\033'; sleep 2; printf ':w\n'; sleep 30; } | vi ~/cold-room.txt &
until grep -q Omar ~/cold-room.txt; do sleep 0.2; done
