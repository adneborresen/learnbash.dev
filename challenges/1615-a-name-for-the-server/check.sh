# shellcheck shell=bash
. /usr/local/lib/learnbash/check-lib.sh
# settings NAME: what ssh would use for this name, without connecting. Of the keys, all are tried.
settings() {
  as_learner ssh -G "$1" 2>&1 | awk '
    $1 == "identityfile" { value[$1] = value[$1] (seen[$1]++ ? " " : "") $2; next }
    $1 ~ /^(user|hostname|port)$/ { value[$1] = $2; next }
    /Bad (owner|config)|bad configuration|line [0-9]+:/ && !problem { problem = $0 }
    END { print value["user"]; print value["hostname"]; print value["port"]; print value["identityfile"]; print problem }'
}
{ read -r user; read -r machine; read -r port; read -r key; read -r problem; } < <(settings nas)
[ -z "$problem" ] || fail "ssh can't use ~/.ssh/config as it is now: ${problem#*/.ssh/config: }"

# What it was at the beginning, or what it is now.
{ read -r web_user; read -r web_machine; read -r web_port; read -r web_key; } < <(settings web01)
[ "$web_user $web_machine $web_port" = "shop web01.shop.test 22" ] && web01=same || web01="$web_machine, port $web_port, as $web_user"

case $machine in
  storage.shop.test) ;;
  nas)
    grep -qsE '^[[:space:]]*alias nas=' "$LEARNER_HOME/.bashrc" "$LEARNER_HOME/.bash_aliases" &&
      fail "There is an alias nas in ~/.bashrc. It works for ssh, but scp and rsync don't know it. All three read ~/.ssh/config."
    [ "$web01" = same ] || fail "ssh doesn't know the name nas yet, and ssh web01 has changed: it goes to $web01. Which name do the new lines in ~/.ssh/config belong to?"
    [ "$user$port" = learner22 ] || fail "ssh nas has settings now, but it looks for a machine whose real name is nas. Where is that name translated into storage.shop.test?"
    fail "ssh doesn't know the name nas yet: it looks for a machine with that name, and there is none." ;;
  *) fail "ssh nas goes to $machine instead of storage.shop.test." ;;
esac
[ "$user" = backup ] || fail "ssh nas goes to the right machine, but as the user $user. The storage server knows you as backup."
[ "$port" = 2222 ] || fail "ssh nas goes to the right machine, but to port $port. This one listens on 2222."

[ "$web01" = same ] || fail "ssh nas is fine now, but ssh web01 has changed: it goes to $web01."
[[ "$web_key " == */id_ed25519\ * ]] || fail "ssh nas is fine now, but ssh web01 is no longer let in: it only tries the key ${web_key//$LEARNER_HOME/\~}. Do the new lines count for all servers?"

out=$(as_learner timeout 20 ssh -o BatchMode=yes nas 'whoami' 2> /run/learnbash/ssh.err)
if [ "$out" != backup ]; then
  err=$(< /run/learnbash/ssh.err)
  [[ $key != *.pub ]] || fail "ssh nas goes to the right place, but IdentityFile names ${key//$LEARNER_HOME/\~}, the public half of the key. ssh needs the private one, without .pub."
  [[ $err == *"are too open"* ]] && fail "ssh doesn't use the key ${key//$LEARNER_HOME/\~}, because others may read it."
  [[ $err == *"Permission denied"* ]] && fail "ssh nas goes to the right place, but the server refuses. Which key does it get? It only accepts ~/.ssh/storage_key."
  fail "ssh nas has the right settings, but doesn't get in${err:+: ${err##*$'\n'}}"
fi
pass "Three letters instead of a note on every screen, and scp knows them too."
