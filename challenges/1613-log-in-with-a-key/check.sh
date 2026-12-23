# shellcheck shell=bash
. /usr/local/lib/learnbash/check-lib.sh
list=/home/shop/.ssh/authorized_keys
tariq=AAAAC3NzaC1lZDI1NTE5AAAAIGqxZ3jdv7G7V01Svsov+zw9ChEYifNf6IKNjvNP9Z34
mine=$(cut -d ' ' -f 2 "$LEARNER_HOME/.ssh/id_ed25519.pub" 2> /dev/null)

# Logs in the way "ssh shop@web01" does. Nobody is there to answer a question.
user=$(as_learner timeout 20 ssh -o BatchMode=yes shop@web01 whoami 2> /run/learnbash/ssh.err)
problem=$(< /run/learnbash/ssh.err)
if [ "$user" != shop ]; then
  [[ $problem != *"are too open"* ]] || fail "ssh doesn't use your private key, because others may read it. Only you should have access to ~/.ssh/id_ed25519."
  if [ -n "$mine" ] && grep -qF -- "$mine" "$list" 2> /dev/null; then
    [[ $problem != *"Host key verification failed"* ]] ||
      fail "Your key is on web01. But your machine doesn't know the server yet: log in once, and answer its question with yes."
    fail "Your key is in the list of shop on web01, but the server ignores the list: other users may write to it, or to the folder it is in."
  fi
  grep -q -- '-----BEGIN' "$list" 2> /dev/null && fail "There is a private key in the list on web01. The server needs the public half, from ~/.ssh/id_ed25519.pub. Press Reset to begin again."
  if [ -n "$mine" ] && grep -qsF -- "$mine" "$LEARNER_HOME/.ssh/authorized_keys"; then
    fail "Your key is in the list of the user learner, so it lets you in as yourself. It should be in the list of the user shop on web01."
  fi
  fail "web01 doesn't know your key yet: without a password, ssh shop@web01 isn't let in."
fi
grep -qF -- "$tariq" "$list" || fail "You get in now. But Tariq's key is no longer in the list on web01, so he is locked out. Press Reset, and add your key to the list instead of replacing it."
for path in "${list%/*}" "$list"; do
  number=$(stat -c %a "$path")
  (((8#$number & 8#022) == 0)) || fail "You get in now. But every user on web01 may change $path, and most servers would ignore the list for that reason."
done
pass "web01 knows you by your key now. The passwords can go."
