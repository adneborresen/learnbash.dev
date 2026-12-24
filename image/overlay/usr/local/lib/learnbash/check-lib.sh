# shellcheck shell=bash
# shellcheck disable=SC2088 # messages show paths as "~/..." on purpose
# Helpers for challenge checkers (check.sh). Source with:
#   . /usr/local/lib/learnbash/check-lib.sh
# A checker passes by exiting 0. The first line it prints is shown to the
# learner, so make it a friendly, specific message.
export LEARNER_HOME=/home/learner
export EXPECTED=/run/learnbash/expected

pass() { echo "${1:-Correct!}"; exit 0; }
fail() { echo "$1"; exit 1; }

# ---------------------------------------------------------------- terminal

# Current directory of the learner's interactive shell on ttyS0.
learner_cwd() {
  local pid
  pid=$(pgrep -t ttyS0 -x bash -o) || return 1
  readlink "/proc/$pid/cwd"
}

# Prints the command that is running in the learner's terminal (for a script
# started with "bash NAME", the script's name); fails when a shell is waiting
# at its prompt.
running_command() {
  local shell own front name word words
  shell=$(pgrep -t ttyS0 -x bash -o) || return 1
  read -r own front < <(ps -o pgid=,tpgid= -p "$shell") || return 1
  [ "$own" != "$front" ] || return 1
  name=$(ps -o comm= -p "$front") || return 1
  if [[ $name == @(bash|sh) ]]; then
    mapfile -d '' -t words 2>/dev/null < "/proc/$front/cmdline"
    # "-bash" is a copy of the login shell, which runs a script without a #! line.
    # Without the name of a script or a command, it's a shell inside the shell.
    [ "${words[0]-}" = -bash ] || name=
    for word in "${words[@]:1}"; do
      case $word in
        --*) ;;
        -*c) name=${words[0]##*[-/]}; break ;;
        -*) ;;
        *) name=${word##*/}; break ;;
      esac
    done
  fi
  [ -n "$name" ] && printf '%s\n' "$name"
}

# ------------------------------------------------------------- answer box

# The learner's answer (from the answer box) without surrounding whitespace.
answer_trimmed() {
  local a=${ANSWER-}
  a=${a#"${a%%[![:space:]]*}"}
  a=${a%"${a##*[![:space:]]}"}
  printf '%s' "$a"
}

# check_answer EXPECTED [WRONG_MESSAGE] [RIGHT_MESSAGE]
check_answer() {
  local given
  given=$(answer_trimmed)
  [ -n "$given" ] || fail "Type your answer into the answer box first."
  [ "$given" = "$1" ] && pass "${3:-Correct!}"
  fail "${2:-Not quite. Have another look.}"
}

# number_answer: prints the answer as a plain whole number (+007 -> 7).
# Fails the check when it isn't one. Use:  given=$(number_answer) || fail "$given"
number_answer() {
  local given
  given=$(answer_trimmed)
  [ -n "$given" ] || fail "Type the number into the answer box first."
  [[ $given =~ ^\+?[0-9]+$ ]] || fail "Enter just the number, without other text."
  given=${given#+}
  given=${given#"${given%%[!0]*}"}
  printf '%s' "${given:-0}"
}

# ------------------------------------------------------------------ files

# same_text FILE EXPECTED_FILE: same bytes; a missing final newline is fine,
# extra blank lines are not.
same_text() {
  [ -f "$1" ] || return 1
  cmp -s "$1" "$2" || { cat "$1"; printf '\n'; } | cmp -s - "$2"
}

# unchanged FILE...: each file (relative to the home folder) is still a
# regular file with the contents saved by `keep` in setup.sh.
unchanged() {
  local file
  for file in "$@"; do
    [ -f "$LEARNER_HOME/$file" ] && [ ! -L "$LEARNER_HOME/$file" ] &&
      cmp -s "$LEARNER_HOME/$file" "$EXPECTED/$file" || return 1
  done
}

# --------------------------------------------------- the learner's scripts

# as_learner COMMAND [ARG...]: runs a command as the learner, in the
# learner's home folder, without a terminal.
as_learner() {
  su -s /bin/bash learner -c 'cd && exec "$@"' -- bash "$@"
}

# in_new_terminal CODE: runs Bash code in a new interactive login shell of the
# learner, as if they opened another terminal: ~/.bashrc is read, aliases work.
# (Bash reads the code line by line, so an alias works from the next line on.)
# Tab completion isn't loaded: it takes most of a new shell's start.
in_new_terminal() {
  BASH_COMPLETION_VERSINFO=0 setsid -w timeout -k 1 10 su -s /bin/bash learner -c 'cd && exec bash -li' <<<"PS1= PS2=
$1
exit" 2>/dev/null
}

# need_script FILE [executable]: FILE (relative to the home folder) exists,
# Bash can read it, and (if asked) it has execute permission and a #! line.
need_script() {
  local path=$LEARNER_HOME/$1 problem
  [ -e "$path" ] || fail "There is no ~/$1 yet."
  [ -f "$path" ] || fail "~/$1 should be a file."
  [ -s "$path" ] || fail "~/$1 is still empty."
  if grep -q $'\r' "$path"; then
    fail "~/$1 has Windows line endings, which confuse Bash. Remove them with: sed -i 's/\\r\$//' ~/$1"
  fi
  problem=$(bash -n "$path" 2>&1) || {
    problem=${problem%%$'\n'*}
    fail "Bash can't read ~/$1: ${problem#"$path: "}"
  }
  [ "${2-}" = executable ] || return 0
  [ "$(head -c 2 "$path")" = '#!' ] || fail "The first line of ~/$1 should say which program runs it: #!/bin/bash"
  as_learner test -x "$path" || fail "~/$1 isn't executable yet: ./$1 would say \"Permission denied\"."
}

# run_script [--again] FILE [ARG...]: runs the learner's script FILE (relative to
# the home folder) the way `./FILE ARG...` would, but in a throwaway copy of
# the home folder, so a check never changes the learner's files. The script
# sees that copy as /home/learner. Afterwards:
#   $out, $err    what it printed to standard output and standard error
#   $status       its exit code
#   $sandbox      the copy of the home folder, to look at files it made
# --again reuses the previous copy instead of starting from a fresh one.
# Variables that change how it runs:
#   stdin=TEXT    text the script can read (default: nothing)
#   prepare=CODE  Bash code run in the copy before the script (as the learner)
#   folder=DIR    folder to start in, relative to home (default: home)
#   seconds=N     time limit (default 12; the whole check has 60)
run_script() {
  local again=""
  [ "$1" = --again ] && { again=1; shift; }
  local file=$1
  shift
  if [ -z "$again" ] || [ -z "${sandbox-}" ]; then
    rm -rf /run/learnbash/home.* # also those of earlier checks
    sandbox=$(mktemp -d /run/learnbash/home.XXXXXX)
    cp -a "$LEARNER_HOME/." "$sandbox"
    chown learner:learner "$sandbox"
    chmod 755 "$sandbox"
  fi
  # The script prints into named pipes. Files would refuse a script that writes
  # to /dev/stderr (they are root's), or it would empty them. `end` gets a line
  # when nobody can write to one of the two any more. Only the first megabyte is
  # kept, or an endless loop that prints would fill the machine's memory. (Without
  # stdbuf, head keeps what it has read until the pipe closes, and that is too late
  # when a program in the background still has it open.)
  local run=/run/learnbash/run
  rm -f "$run".*
  mkfifo -m 622 "$run.out" "$run.err" "$run.end"
  # shellcheck disable=SC2094 # they are pipes
  exec 5<>"$run.end" 8<>"$run.out" 9<>"$run.err" 6<"$run.out" 7<"$run.err"
  { stdbuf -o0 head -c 1000000 <&6 > "$run.out.txt"; read -r -N 1 -u 6 && cat <&6 > /dev/null; echo >&5; } 7<&- 8>&- 9>&- &
  { stdbuf -o0 head -c 1000000 <&7 > "$run.err.txt"; read -r -N 1 -u 7 && cat <&7 > /dev/null; echo >&5; } 6<&- 8>&- 9>&- &
  # The code and the names come from a file. On the command line, the script's own
  # `pgrep -f NAME` would find them there, and `pkill -f NAME` would end the check.
  # (It is opened here, because the learner may not enter the folder.)
  printf '%s\0' "${prepare-}" "${folder-}" "$file" "$@" > "$run.args"
  # shellcheck disable=SC2016 # expanded by the inner shells
  printf '%s' "${stdin-}" | timeout -k 1 "${seconds:-12}" /bin/busybox unshare -m /bin/sh -c '
    mount --bind "$1" /home/learner && exec su -s /bin/bash learner -c '\''
      mapfile -d "" -t args <&4; exec 4<&-
      set -- "${args[@]}"; unset args
      code=$1 dir=$2 file=$3; shift 3
      cd "/home/learner/$dir" || exit 125
      [ -z "$code" ] || eval "$code"
      if [ -x "/home/learner/$file" ]; then exec "/home/learner/$file" "$@"; else exec bash "/home/learner/$file" "$@"; fi
    '\''' sh "$sandbox" \
    4<"$run.args" >&8 2>&9 5>&- 6<&- 7<&- 8>&- 9>&-
  status=$?
  exec 6<&- 7<&- 8>&- 9>&-
  if [ "$status" = 124 ] || [ "$status" = 137 ]; then
    fail "~/$file was still running after ${seconds:-12} seconds. Does a loop never end, or does it wait for input?"
  fi
  # If something is still running in the background, the pipes stay open. What it
  # prints within a second still counts.
  read -r -t 1 -u 5 && read -r -t 1 -u 5
  exec 5>&-
  # shellcheck disable=SC2034 # used by the checkers
  { out=$(< "$run.out.txt") err=$(< "$run.err.txt"); } 2>/dev/null # Bash warns about zero bytes
}
