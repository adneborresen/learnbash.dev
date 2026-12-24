sudo useradd -m -s /bin/bash -G fair nadia
sudo usermod -aG fair tomasz
sudo chown -R :fair /srv/fair
sudo chmod -R u=rwX,g=rwX,o= /srv/fair
sudo find /srv/fair -type d -exec chmod g+s {} +
