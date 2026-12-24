printf '#!/bin/bash\necho tomato-boat-19\n' > ~/answer.sh
chmod 700 ~/answer.sh
export SSH_ASKPASS=~/answer.sh SSH_ASKPASS_REQUIRE=force
cat ~/.ssh/id_ed25519.pub | ssh -o StrictHostKeyChecking=accept-new shop@web01 'cat >> ~/.ssh/authorized_keys'
