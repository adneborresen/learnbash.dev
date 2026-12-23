# shellcheck shell=bash
. /usr/local/lib/learnbash/check-lib.sh
need_script guess.sh executable

# One run for four games. A script that goes on asking when nobody is there any
# more is stopped by the limit for the size of a file.
# shellcheck disable=SC2016 # runs in the copy of the home folder
prepare='play() { # play GAME NUMBER GUESS...
    local game=$1; echo "$2" > marbles.txt; shift 2
    printf "%s\n" "$@" > .in
    (ulimit -f 8; ./guess.sh < .in) > .$game.out 2>&1; echo $? > .$game.status
  }
  play first 37 60 9 "" lots 08 7.5 -5 "3 7" 37 99
  play lost 100 1 two 2 3 4 5 6 7 100
  play left 80 50
  echo 1 > marbles.txt' stdin=$'64\n32\n16\n8\n4\n2\n1\n1\n' seconds=20 run_script guess.sh
printf '%s\n' "$out" "$err" > "$sandbox/.seventh.out"
echo "$status" > "$sandbox/.seventh.status"

answers='(too low|too high|please type a whole number|correct!( guesses: *[0-9]*)?|out of guesses\. there are *[0-9]* marbles\.?)(.*)$'
shopt -s nocasematch

# game NAME NUMBER GUESS=ANSWER...: compares the answers in that game, one by one.
game() {
  local number=$2 pair guess want got i=0 line lines replies=() problem=""
  mapfile -t lines < "$sandbox/.$1.out"
  shift 2
  for line in "${lines[@]:0:100}"; do
    [[ -n $problem || ! $line =~ line\ [0-9]+:\ .* ]] || problem="  Bash says: ${BASH_REMATCH[0]}"
    while [[ $line =~ $answers ]]; do # a question may stand on the same line
      replies+=("${BASH_REMATCH[1]}") line=${BASH_REMATCH[3]}
    done
  done
  for pair in "$@"; do
    guess=${pair%%=*} want=${pair#*=} got=${replies[i]-}
    i=$((i + 1))
    [ "$got" != "$want" ] || continue
    # An error message helps if it is about this line, or if nothing works.
    [ -z "$got" ] || [[ -n $guess && $problem == *"$guess"* ]] || problem=""
    case $guess in
      "") guess="an empty line" ;;
      after) fail "There are $number marbles, and the seventh guess was wrong too. Now the script should print: $want  It printed: ${got:-nothing}$problem" ;;
      *) guess="\"$guess\"" ;;
    esac
    fail "There are $number marbles. Line $i of the input is $guess. The answer should be: $want  It was: ${got:-nothing}$problem"
  done
  [ "${#lines[@]}" -lt 100 ] || fail "Somebody guesses once and walks away. There is no more input, but the script goes on asking, without end. What does read do when there is nothing left to read?"
  [ -z "${replies[i]-}" ] || [ "$i" != 1 ] || fail "Somebody guesses once and walks away. There is no more input, but before the script ends, it still says: ${replies[i]}"
  [ -z "${replies[i]-}" ] || fail "There are $number marbles, and the input has $i lines. After the last answer, the script goes on: ${replies[i]}"
}
ends() { # ends NAME STATUS WHEN
  local got
  got=$(<"$sandbox/.$1.status")
  [ "$got" = "$2" ] || fail "$3, the exit status should be $2. It was $got."
}
word="Please type a whole number"

game first 37 60="Too high" 9="Too low" ="$word" lots="$word" 08="Too low" 7.5="$word" -5="$word" "3 7=$word" 37="Correct! Guesses: 4"
ends first 0 "After the right number"
game lost 100 1="Too low" two="$word" 2="Too low" 3="Too low" 4="Too low" 5="Too low" 6="Too low" 7="Too low" after="Out of guesses. There are 100 marbles."
ends lost 1 "After seven wrong guesses"
game seventh 1 64="Too high" 32="Too high" 16="Too high" 8="Too high" 4="Too high" 2="Too high" 1="Correct! Guesses: 7"
ends seventh 0 "After a correct seventh guess"

game left 80 50="Too low"
ends left 1 "If the input ends before the game is won"
pass "The game understands every guess, and everything that isn't one."
