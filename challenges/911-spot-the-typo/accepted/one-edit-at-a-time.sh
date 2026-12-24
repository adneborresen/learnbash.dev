sed -i '7s/$/; then/' ~/close-day.sh
bash -n close-day.sh
sed -i '17s/$/"/' ~/close-day.sh
bash -n close-day.sh
sed -i '16s/$/done/' ~/close-day.sh
bash -n close-day.sh
