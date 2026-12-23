curl -s http://parcels.test/7315.json | grep -o 'pickup.*' | cut -c 1-160
