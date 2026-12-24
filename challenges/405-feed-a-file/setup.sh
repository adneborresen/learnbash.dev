# shellcheck shell=bash
. /usr/local/lib/learnbash/setup-lib.sh
cd "$LEARNER_HOME" || exit 1
cat > parcels.txt <<'EOF'
Cork;820
Turin;2350
Sendai;640
Trondheim;1200
Pune;5900
Lyon;1000
Bradford;310
Uppsala;4480
Porto;7250
Accra;930
Gdansk;1750
Hobart;2990
Galway;480
Montreal;12400
EOF
cat > postage.sh <<'EOF'
#!/bin/bash
# Works out the postage for every line it reads: town;grams
if [ $# -gt 0 ]; then
  echo "postage.sh: I don't open files ('$1'). I read the parcels from my input." >&2
  exit 1
fi
while IFS=';' read -r town grams; do
  case $grams in
    '' | *[!0-9]*) echo "postage.sh: this isn't town;grams: $town" >&2; continue ;;
  esac
  if [ "$grams" -le 1000 ]; then price=4.90
  elif [ "$grams" -le 2000 ]; then price=6.40
  elif [ "$grams" -le 5000 ]; then price=9.80
  else price=16.50
  fi
  echo "$town, $grams g: $price"
done
EOF
chmod 755 postage.sh
keep parcels.txt postage.sh
bash postage.sh < parcels.txt > "$EXPECTED/postage.txt"
fix_owner
