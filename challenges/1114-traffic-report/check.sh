# shellcheck shell=bash
. /usr/local/lib/learnbash/check-lib.sh
file=$LEARNER_HOME/traffic.txt
unchanged access.log || fail "~/access.log has changed. Press Reset to get it back, and save the report as ~/traffic.txt."
[ -e "$file" ] || fail "There is no ~/traffic.txt yet."
[ -f "$file" ] || fail "~/traffic.txt should be a file."
[ -s "$file" ] || fail "~/traffic.txt is empty. Try your steps one by one, and look for error messages."
well_done="312 visits by people, neatly added up. Amina sends the producer of the programme a tin robot."
same_text "$file" "$EXPECTED/traffic.txt" && pass "$well_done"

mapfile -t got < "$file"
mapfile -t want < "$EXPECTED/traffic.txt"
for i in "${!got[@]}"; do # spaces at the end can't be seen
  while [ "${got[i]}" != "${got[i]%[ $'\r']}" ]; do got[i]=${got[i]%?}; done
done
declare -A visits bytes seen
for line in "${want[@]:1}"; do
  read -r page v b <<<"$line"
  visits[$page]=$v bytes[$page]=$b
done

read -r -a words <<<"${got[0]}"
if [ "${words[*]}" != "Page Visits Bytes" ]; then
  n=$(grep -nE '^ *Page +Visits +Bytes' "$file") || fail "The first line should have the titles Page, Visits and Bytes. It is \"${got[0]:0:70}\"."
  fail "The titles are on line ${n%%:*} of the report, not at the top. Did they go through the sorting as well?"
fi

# what_else PAGE VISITS BYTES: which requests too many would explain these numbers?
what_else() {
  awk -v page="$1" -v visits="$2" -v bytes="$3" '
    { p = $7; sub(/\?.*/, "", p) }
    p == page { all++; allb += $10 }
    p == page && $9 == 200 { good++; goodb += $10 }
    p == page && $9 == 200 && !/[Bb]ot\// { nobots++ }
    p == page && !/[Bb]ot\// { people++; peopleb += $10 }
    p == page && !/[Bb]ot\// && $9 == 200 && $7 !~ /\?/ { plain++ }
    p == page && $9 == 200 && tolower($0) !~ /bot/ { nobot++ }
    END {
      if (visits == all && all > good && all > people) print "This number includes bots, and requests with another status than 200."
      else if (visits == good) print "This number includes requests from bots."
      else if (visits == people) print "This number includes requests with another status than 200."
      else if (visits == nobot) print "Requests by people are missing: on some lines, \"bot\" is a part of something else."
      else if (visits == plain) print "The addresses with a ? behind the page are missing."
      else if (bytes == peopleb) print "This number includes error pages with a size of 200 bytes. What counts is the status 200."
      else if (visits > nobots && visits < good) print "This number includes some of the bots. Their names end in bot or in Bot."
      else if (bytes == allb || bytes == goodb) print "This number includes requests that do not count."
    }' "$EXPECTED/access.log"
}

for line in "${got[@]:1}"; do
  [ -n "$line" ] || fail "There is an empty line in the report."
  read -r page v b rest <<<"$line"
  case $page in
    *\?*) fail "This line of the report is about an address with an addition: \"$line\" What begins with the ? doesn't belong to the page." ;;
    /robots.txt) fail "/robots.txt is in the report, but only bots have read it. Is each of them left out?" ;;
  esac
  if [ -z "${visits[$page]-}" ]; then
    grep -qF " $page " "$EXPECTED/access.log" || fail "Each line should have a page, its visits and its bytes. This one is different: \"${line:0:70}\""
    fail "$page is in the report, but nobody has seen that page: none of the requests for it has the status 200."
  fi
  [ -z "${seen[$page]-}" ] || fail "$page is in the report more than once. There should be one line for each page."
  seen[$page]=yes
  [[ -n $b && -z $rest ]] || fail "The line for $page should have three columns: the page, the visits and the bytes. It is \"$line\"."
  [ "$v" = "${visits[$page]}" ] || fail "$page had ${visits[$page]} visits that count. The report says $v. $(what_else "$page" "$v" "$b")"
  [ "$b" = "${bytes[$page]}" ] || fail "The visits of $page are right, but its answers add up to ${bytes[$page]} bytes. The report says $b."
done
for line in "${want[@]:1}"; do
  page=${line%% *}
  [ -n "${seen[$page]-}" ] || {
    [[ $page != *bot* ]] || fail "$page is missing from the report. There is \"bot\" in its name, but it's a product, and people looked at it."
    fail "$page is missing from the report. It had ${visits[$page]} visits."
  }
done
for i in "${!want[@]}"; do
  [ "${got[i]}" != "${want[i]}" ] || continue
  [ "${got[i]%% *}" = "${want[i]%% *}" ] || fail "All numbers are right. The page with the most visits should come first. Below the titles, line $i is ${got[i]%% *}, and it should be ${want[i]%% *}."
  # A web page shows several spaces as one, so each gets a dot.
  fail "All numbers are right, but the columns aren't where they should be. With a · for each space, this line should be: ${want[i]// /·}  It is: ${got[i]// /·}"
done
pass "$well_done"
