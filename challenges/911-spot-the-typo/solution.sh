bash -n ./close-day.sh
cat > ~/close-day.sh <<'EOF'
#!/bin/bash
# Closes the day: moves all orders of today to the archive.
cat ~/today/*.txt > ~/archive/day.txt
rm ~/today/*.txt

orders=$(wc -l < ~/archive/day.txt)
if (( orders > 5 )); then
  echo "A good day: $orders orders."
else
  echo "Orders today: $orders"
fi

for desk in web phone shop; do
  grep "^$desk " ~/archive/day.txt > ~/archive/"$desk.txt"
  echo "Archived: $desk"
done

echo "The day is closed. Good night!"
EOF
bash -n ./close-day.sh
./close-day.sh
