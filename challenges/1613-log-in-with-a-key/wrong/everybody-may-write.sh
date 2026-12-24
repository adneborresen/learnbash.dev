printf '#!/bin/bash\necho tomato-boat-19\n' > ~/answer.sh
chmod 700 ~/answer.sh
export SSH_ASKPASS=~/answer.sh SSH_ASKPASS_REQUIRE=force
ssh -o StrictHostKeyChecking=accept-new shop@web01 'cat >> ~/.ssh/authorized_keys; chmod 777 ~/.ssh' < ~/.ssh/id_ed25519.pub
