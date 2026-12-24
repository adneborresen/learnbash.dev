# shellcheck shell=bash
. /usr/local/lib/learnbash/setup-lib.sh
cd "$LEARNER_HOME" || exit 1
mkdir -p "$EXPECTED"
awk -F'|' -v names="$EXPECTED/names" '
  BEGIN { print "[" }
  {
    printf "%s  {\n    \"id\": %d,\n    \"customer\": \"%s\",\n    \"product\": \"%s\",\n    \"value\": %s,\n    \"reason\": \"%s\"\n  }", (NR > 1 ? ",\n" : ""), 880 + NR, $1, $2, $3, $4
    if ($3 + 0 > 100) print $1 > names
  }
  END { print "\n]" }' > returns.json <<'EOF'
Aurelie Marchand|desk lamp|49.90|too bright
Tomoko Ishii|wool blanket|129.00|changed their mind
Oluwaseun Balogun|set of 100 tea lights|12.50|damaged
Ruben de Wit|oak table|1249.00|damaged
Nadira Karimova|teapot|95.00|wrong colour
Sean O'Connor|floor lamp|100.00|too small
Ximena Prado|egg timer|9.00|doesn't ring
Lars Holm|office chair|240.00|creaks
Farah Siddiqui|kitchen scales|34.95|arrived too late
Pavel Novak|set of knives|99.95|damaged
Mirembe Okello|garden bench|315.50|damaged
Ines Carvalho|soup bowls|58.00|order over 100 euros, one bowl broken
Ha-eun Seo|mirror|100.50|scratched
Bogdan Ilie|door mat|19.90|wrong colour
Lindiwe Ndlovu|bed linen|86.00|changed their mind
Ezra Cohen|bookshelf|179.00|too high
EOF
keep returns.json
fix_owner
