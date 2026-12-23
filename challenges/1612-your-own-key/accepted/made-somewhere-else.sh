ssh-keygen -q -t ed25519 -N "" -f ~/key
mkdir -m 700 ~/.ssh
mv key ~/.ssh/id_ed25519
mv key.pub ~/.ssh/id_ed25519.pub
cp ~/.ssh/id_ed25519.pub /srv/keys/learner.pub
