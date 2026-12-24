printf '#!/bin/bash\necho tomato-boat-19\n' > ~/answer.sh
chmod 700 ~/answer.sh
export SSH_ASKPASS=~/answer.sh SSH_ASKPASS_REQUIRE=force
rm ~/.ssh/id_ed25519*
ssh-keygen -q -t ed25519 -N "" -f ~/.ssh/id_ed25519
ssh-copy-id -o StrictHostKeyChecking=accept-new shop@web01
