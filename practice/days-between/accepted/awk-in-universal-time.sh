awk 'BEGIN { print (mktime("2026 06 30 12 00 00", 1) - mktime("2023 11 17 12 00 00", 1)) / 86400 }'
date -d '2023-11-17 + 956 days' +%F
