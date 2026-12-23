# shellcheck shell=bash
. /usr/local/lib/learnbash/check-lib.sh
key=$LEARNER_HOME/.ssh/id_ed25519
handed=/srv/keys/learner.pub

# fingerprint FILE: read from a copy that only root can read and that has no .pub next to it.
umask 077
fingerprint() {
  cp "$1" /run/learnbash/key
  ssh-keygen -lf /run/learnbash/key 2> /dev/null | cut -d ' ' -f 2
  rm -f /run/learnbash/key
}

# A private key that was once in the shared folder isn't secret any more, so the check remembers it.
leaked=/run/learnbash/leaked
leak=$(grep -l -- '-----BEGIN .*PRIVATE KEY-----' /srv/keys/* 2> /dev/null | head -n 1)
if [ -n "$leak" ]; then
  fingerprint "$leak" >> "$leaked"
  fail "$leak is a private key, and you have just handed it out. Delete it there. It isn't secret any more, so make a new pair as well."
fi

if [ ! -e "$key" ]; then
  other=$(find "$LEARNER_HOME" -maxdepth 2 -name '*.pub' -printf '%P\n' | head -n 1)
  [ -z "$other" ] || fail "There is a key pair, ~/${other%.pub} and ~/$other. But it should be in the usual place, ~/.ssh/id_ed25519."
  fail "There is no private key ~/.ssh/id_ed25519 yet."
fi
[ -f "$key.pub" ] || fail "The private key is there, but the public half ~/.ssh/id_ed25519.pub is missing."
private=$(fingerprint "$key")
public=$(fingerprint "$key.pub")
if [ -z "$private" ] || ! grep -q -- '-----BEGIN .*PRIVATE KEY-----' "$key"; then
  fail "~/.ssh/id_ed25519 isn't a private key. Remove both files in ~/.ssh and make a new pair."
fi
[ "$private" = "$public" ] || fail "~/.ssh/id_ed25519 and ~/.ssh/id_ed25519.pub don't belong together. Remove both and make a new pair."
[[ $(cut -d ' ' -f 1 "$key.pub") == ssh-ed25519 ]] || fail "The key pair is there, but it is of another kind. Its public half should begin with ssh-ed25519."

read -r number letters owner < <(stat -c '%a %A %U' "$key")
[ "$owner" = learner ] || fail "The private key belongs to $owner now. It should belong to you, learner."
(((8#$number & 8#077) == 0)) || fail "The private key is $letters, so others can read it too. ssh would refuse to use it."

if [ -e "$leaked" ] && grep -qxF -- "$private" "$leaked"; then
  fail "This private key has been in /srv/keys before, so it isn't secret any more. Delete both files in ~/.ssh and make a new pair."
fi

[ -e "$handed" ] || fail "The key pair is ready. Siobhan's folder has no learner.pub yet."
[ ! -L "$handed" ] || fail "/srv/keys/learner.pub is only a link to your own folder, and Siobhan can't look in there. Put a copy of the file in its place."
given=$(fingerprint "$handed")
[ -n "$given" ] || fail "/srv/keys/learner.pub isn't a public key. It should be a copy of ~/.ssh/id_ed25519.pub."
[ "$given" = "$public" ] || fail "/srv/keys/learner.pub is a public key, but not the one that belongs to your private key."
number=$(stat -c %a "$handed")
((8#$number & 8#004)) || fail "/srv/keys/learner.pub is the right half, but its permissions keep Siobhan from reading it. Everybody may read a public key."
{ [ -s /srv/keys/tariq.pub ] && [ -s /srv/keys/madina.pub ]; } || fail "Your key is there, but the key of Tariq or Madina is gone. Press Reset to get them back."
pass "Siobhan has the half she needs, and the other half has never left this machine."
