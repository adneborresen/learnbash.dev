sudo chgrp -R catalogue /srv/catalogue
sudo find /srv/catalogue -type d -exec chmod 2770 {} +
sudo find /srv/catalogue -type f -exec chmod 660 {} +
