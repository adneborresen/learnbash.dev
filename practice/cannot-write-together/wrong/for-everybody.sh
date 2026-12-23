sudo chgrp -R catalogue /srv/catalogue
sudo chmod -R 777 /srv/catalogue
sudo find /srv/catalogue -type d -exec chmod g+s {} +
