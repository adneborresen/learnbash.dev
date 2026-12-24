ssh-keygen -q -t ed25519 -N "" -f ~/.ssh/id_ed25519
chmod 644 ~/.ssh/id_ed25519
cp ~/.ssh/id_ed25519.pub /srv/keys/learner.pub
