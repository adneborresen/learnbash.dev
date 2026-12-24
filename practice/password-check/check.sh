# shellcheck shell=bash
# shellcheck disable=SC2016 # the passwords contain a $
. /usr/local/lib/learnbash/check-lib.sh
need_script password-check.sh executable

# One run for all passwords: one per line in $stdin. Number N leaves its output in .N.out, .N.err and .N.status.
passwords=('Correct7Horse' 'abcdefghi' '0123456789' 'Te4\*$HOME' 'My PassWord 2026' ' Abcdefgh12' '')
stdin=$(printf '%s\n' "${passwords[@]}" x) prepare='n=0
  mapfile -t lines
  for line in "${lines[@]:0:7}"; do
    n=$((n + 1))
    printf "%s\n" "$line" | ./password-check.sh > ".$n.out" 2> ".$n.err"
    echo $? > ".$n.status"
  done' seconds=20 run_script password-check.sh
rules=("Too short" "No digit" "No small letter" "No capital letter" "Contains a space" "Contains the word password")

wants() { # wants N [MESSAGE...]: the rules that password N breaks
  local password=${passwords[$1 - 1]} rule expected=$'\n' heard shown said
  shown="For the password \"$password\""
  [ -n "$password" ] || shown="For an empty line"
  out=$(< "$sandbox/.$1.out") err=$(< "$sandbox/.$1.err") status=$(< "$sandbox/.$1.status")
  shift
  [ $# = 0 ] || printf -v expected '\n%s' "$@" $'\n'
  heard=$'\n'$err$'\n' said=${err//$'\n'/, }
  for rule in "${rules[@]}"; do
    if [[ $expected == *$'\n'"$rule"$'\n'* ]]; then
      [[ $heard == *$'\n'"$rule"$'\n'* ]] && continue
      [[ $out != *"$rule"* ]] || fail "$shown, \"$rule\" came out on the normal output. It belongs on the error output."
      fail "$shown, the script should say on the error output: $rule  It said: ${said:-nothing}"
    fi
    [[ $heard$'\n'$out$'\n' != *$'\n'"$rule"$'\n'* ]] || fail "$shown, the script says \"$rule\", but that isn't true."
  done
  if [ $# = 0 ]; then
    [ "$out" = "Good enough" ] || fail "$shown, which keeps all the rules, the script should print: Good enough  It printed: ${out:-nothing}${err:+  On the error output: ${err%%$'\n'*}}"
    [ "$status" = 0 ] || fail "$shown, the script says that it's good enough, but ends with exit status $status instead of 0."
  else
    [ -z "$out" ] || fail "$shown, nothing should come out on the normal output. This did: ${out%%$'\n'*}"
    [ "$status" = 1 ] || fail "$shown, all problems are reported, but the exit status is $status. It should be 1."
  fi
}
wants 1
wants 2 "Too short" "No digit" "No capital letter"
wants 3 "No small letter" "No capital letter"
wants 4
wants 5 "Contains a space" "Contains the word password"
wants 6 "Contains a space"
wants 7 "Too short" "No digit" "No small letter" "No capital letter"
pass "Seven passwords, and everyone learns exactly what is wrong with theirs."
