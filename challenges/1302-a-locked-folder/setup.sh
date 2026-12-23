# shellcheck shell=bash
. /usr/local/lib/learnbash/setup-lib.sh
cd "$LEARNER_HOME" || exit 1
mkdir -p catalogue/{texts,prices,photos}
cd catalogue || exit 1
printf 'Tents for two, three or five people. The blue one stands by itself.\n' > texts/tents.txt
printf 'Hammocks made of cotton, with a stand or without.\n' > texts/hammocks.txt
printf 'parasol 49.00\nwatering can 18.50\n' > prices/garden.txt
printf 'tent for two 119.00\nhammock 64.00\n' > prices/camping.txt
printf 'photo of the blue tent\n' > photos/tent-blue.jpg
printf 'photo of a hammock between two trees\n' > photos/hammock.jpg
mkdir -p "$EXPECTED"
cat texts/* prices/* photos/* > "$EXPECTED/files"
fix_owner
chmod 600 texts
chmod 300 prices
chmod 500 photos
