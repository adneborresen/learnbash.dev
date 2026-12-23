# shellcheck shell=bash
. /usr/local/lib/learnbash/setup-lib.sh
cd "$LEARNER_HOME" || exit 1
# 36 countries. 2026 adds up to 9202 parcels, 2025 to 8474. If the header line is added as
# well, the totals are too high by the number of the year: 11228 and 10499.
cat > parcels.txt <<'EOF'
country;2025;2026
Australia;61;74
Austria;402;437
Belgium;388;351
Brazil;17;29
Canada;143;166
Chile;8;12
Croatia;52;71
Czech Republic;211;248
Denmark;534;512
Estonia;66;80
Finland;297;341
France;903;1012
Germany;1488;1604
Greece;74;69
Hungary;93;118
Iceland;41;57
Ireland;256;270
Italy;498;533
Japan;22;48
Latvia;39;44
Lithuania;58;63
Luxembourg;71;66
Mexico;9;14
Netherlands;612;655
New Zealand;24;31
Norway;377;420
Poland;405;489
Portugal;188;203
Singapore;12;19
Slovakia;47;52
Slovenia;33;38
South Korea;15;27
Spain;361;394
Sweden;452;430
Switzerland;199;184
United States;18;41
EOF
fix_owner
