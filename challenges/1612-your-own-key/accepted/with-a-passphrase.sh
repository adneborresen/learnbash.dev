ssh-keygen -q -t ed25519 -N "four blue teapots" -C "learner, night shift" -f ~/.ssh/id_ed25519
cat ~/.ssh/id_ed25519.pub > /srv/keys/learner.pub
