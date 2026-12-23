tar -cf - lamps.html pictures | ssh shop@web01 'tar -xf - -C www'
ssh shop@web01 cat reports/visitors.csv > visitors.csv
