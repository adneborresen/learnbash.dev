tail -n +2 ~/payments.csv | cut -d , -f 4 | paste -sd + | bc
