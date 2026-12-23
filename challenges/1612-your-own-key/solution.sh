cat /srv/keys/*
ssh-keygen -t ed25519 -f ~/.ssh/id_ed25519 -N ""
ls -l ~/.ssh
cp ~/.ssh/id_ed25519.pub /srv/keys/learner.pub
