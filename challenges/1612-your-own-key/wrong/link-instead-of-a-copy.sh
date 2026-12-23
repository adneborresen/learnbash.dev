ssh-keygen -q -t ed25519 -N "" -f ~/.ssh/id_ed25519
ln -s ~/.ssh/id_ed25519.pub /srv/keys/learner.pub
