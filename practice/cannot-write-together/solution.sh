ls -la /srv/catalogue
id kim; id noor
sudo chgrp -R catalogue /srv/catalogue
sudo chmod -R g+w /srv/catalogue
sudo find /srv/catalogue -type d -exec chmod g+s {} +
sudo -iu kim touch /srv/catalogue/test
ls -la /srv/catalogue
sudo rm /srv/catalogue/test
