# shellcheck shell=bash
. /usr/local/lib/learnbash/setup-lib.sh
host_names parcels.test
mkdir -p /srv/parcels
echo '<h1>Parcels</h1>' > /srv/parcels/index.html
# Everything on one line, like most servers send it, and / written as \/, like many of them do.
awk 'BEGIN {
  printf "{\"parcel\":7315,\"state\":\"waiting\",\"weight\":2.4,\"insured\":false,"
  printf "\"sender\":{\"name\":\"The shop\",\"city\":\"Ghent\",\"code\":\"SH\\/04\\/12\"},"
  printf "\"receiver\":{\"name\":\"Olga Lindqvist\",\"street\":\"Kungsgatan 41\",\"city\":\"Uppsala\",\"code\":\"753 21\"},"
  printf "\"tried\":{\"place\":\"Kungsgatan 41\",\"result\":\"nobody at home\",\"code\":\"D1\\/19\\/A\"},"
  n = split("Ghent|Antwerp|Venlo|Osnabrueck|Bremen|Hamburg|Flensburg|Kolding|Odense|Roskilde|Malmo|Lund|" \
    "Helsingborg|Halmstad|Varnamo|Jonkoping|Odeshog|Linkoping|Norrkoping|Nykoping|Sodertalje|Stockholm|Marsta|Uppsala", city, "|")
  srand(1610)
  printf "\"events\":["
  for (i = 1; i <= n; i++)
    printf "%s{\"day\":\"2027-02-%02d\",\"time\":\"%02d:%02d\",\"place\":\"%s\",\"code\":\"%c%d\\/%02d\\/%c\"}", (i > 1 ? "," : ""),
      3 + i / 4, 6 + (i * 5) % 14, int(rand() * 60), city[i], 65 + int(rand() * 9), 1 + int(rand() * 9), int(rand() * 60), 65 + i % 3
  printf "],"
  printf "\"pickup\":{\"place\":\"Kiosk \\\"Resecentrum\\\"\",\"street\":\"Stationsgatan 12\",\"city\":\"Uppsala\",\"open\":\"07:00-21:00\",\"code\":\"K7\\/22\\/B\",\"until\":\"2027-02-19\"},"
  printf "\"return\":{\"allowed\":true,\"until\":\"2027-03-12\",\"code\":\"R7\\/22\\/B\"},"
  print "\"questions\":{\"phone\":\"+32 555 0134\",\"code\":\"HELP\"}}"
}' > /srv/parcels/7315.json
start_web_server /srv/parcels 80
fix_owner
